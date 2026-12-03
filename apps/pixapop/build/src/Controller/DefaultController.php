<?php

namespace App\Controller;

use Liip\ImagineBundle\Imagine\Cache\CacheManager;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\DependencyInjection\Attribute\Autowire;
use Symfony\Component\Filesystem\Filesystem;
use Symfony\Component\Finder\Finder;
use Symfony\Component\HttpFoundation\RedirectResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\BadRequestHttpException;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

class DefaultController extends AbstractController
{
    public function __construct(
        #[Autowire('%env(APP_PHOTO_DIR)%')]
        private readonly string $photoDir,
    ) {
    }

    public function index(Request $request): Response
    {
        $fileSystem = new Filesystem();
        $finder = new Finder();

        if (!$fileSystem->exists($this->photoDir)) {
            throw new BadRequestHttpException('Non-existent directory');
        }

        $galleries = [];
        foreach ($finder->files()->in($this->photoDir)->depth(0) as $x => $file) {
            if (!$data = @exif_read_data($file->getRealPath())) {
                continue;
            }
            $time = new \DateTime(sprintf('@%d', $data['FileDateTime']));
            if (isset($data['DateTimeOriginal'])) {
                $time = new \DateTime($data['DateTimeOriginal']);
            }
            $galleries[$time->format('Y-m')][$time->getTimestamp() . $x] = [
                'name' => $file->getFilename(),
                'time' => $time->getTimestamp(),
                'size' => $file->getSize()
            ];
        }
        krsort($galleries);
        foreach ($galleries as $month => &$gallery) {
            krsort($gallery);
            $gallery = array_values($gallery);
        }
        unset($gallery);

        return $this->render('index.html.twig', [
            'locale' => substr($request->getPreferredLanguage() ?? 'en', 0, 2),
            'pixapop' => $galleries
        ]);
    }

    public function preview(
        #[Autowire(service: 'liip_imagine.cache.manager')]
        CacheManager $cacheManager,
        int $width, int $height, string $name): RedirectResponse
    {
        $finder = new Finder();
        $finder->files()->in($this->photoDir)->depth(0)->name($name);

        foreach ($finder as $file) {
            if (!$data = @exif_read_data($file->getRealPath())) {
                continue;
            }
            return $this->redirect(
                $cacheManager->getBrowserPath(
                    $file->getFilename(),
                    'preview',
                    ['scale' => ['dim' => [$width, $height]]]
                )
            );
        }
        throw new NotFoundHttpException();
    }
}
