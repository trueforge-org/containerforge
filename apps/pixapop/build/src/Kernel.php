<?php

namespace App;

use Symfony\Bundle\FrameworkBundle\Kernel\MicroKernelTrait;
use Symfony\Component\HttpKernel\Kernel as BaseKernel;

class Kernel extends BaseKernel
{
    use MicroKernelTrait;

    // The image is read-only: keep the compiled container and logs in the scratch directory.
    public function getCacheDir(): string
    {
        return ($_SERVER['APP_CACHE_DIR'] ?? sys_get_temp_dir().'/pixapop').'/cache/'.$this->environment;
    }

    public function getLogDir(): string
    {
        return ($_SERVER['APP_CACHE_DIR'] ?? sys_get_temp_dir().'/pixapop').'/log';
    }
}
