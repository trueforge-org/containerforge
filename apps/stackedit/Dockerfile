# Build stage: the v5 editor is built from the tagged source with the base's Node and npm.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9 AS builder

ARG VERSION

USER root
ENV HOME=/tmp
WORKDIR /tmp/src

RUN curl -fsSL "https://github.com/benweet/stackedit/archive/refs/tags/v${VERSION}.tar.gz" | tar xz -C /tmp/src --strip-components=1 && \
    # abcjs pulls MIDI.js from git+ssh, which is not fetchable anonymously in CI
    # (no ssh key, and HTTPS needs auth). stub it out so npm install never touches git.
    # stackedit only imports abcjs's tunebook_svg entry, which does not import midi,
    # so the stub is safe at build time.
    # node-sass has no native binding for Node 26 and won't compile here, so swap it
    # for dart-sass (sass), which sass-loader falls back to. stackedit only builds
    # scss/sass styles for its own editor UI; this is safe at build time.
    node -e 'const fs=require("fs");const path=require("path");const pkg=JSON.parse(fs.readFileSync("package.json","utf8"));const stubDir="stub-midi";fs.mkdirSync(stubDir,{recursive:true});fs.writeFileSync(path.join(stubDir,"package.json"),JSON.stringify({name:"midi",version:"0.0.0",main:"index.js"},null,2));fs.writeFileSync(path.join(stubDir,"index.js"),"module.exports = {};\n");pkg.overrides=pkg.overrides||{};pkg.overrides.midi="file:"+stubDir;delete pkg.dependencies["node-sass"];delete pkg.devDependencies["node-sass"];pkg.devDependencies.sass="^1.0.0";fs.writeFileSync("package.json",JSON.stringify(pkg,null,2));console.log("overrides.midi:",pkg.overrides.midi," deps.sass:",pkg.devDependencies.sass);' && \
    # --ignore-scripts skips install-time scripts that fail in this environment:
    # phantomjs-prebuilt extracts a .tar.bz2 (bzip2 not in the base image) and
    # sqlite3@4.0.9 won't compile on the base image's Node 26. Neither native
    # binding is needed by the build (stackedit only uses abcjs's tunebook_svg).
    npm install --unsafe-perm --ignore-scripts && \
    # node-sass has no native binding for Node 26 and sass-loader@7 hardcodes it,
    # so point sass-loader at dart-sass (sass), which we installed above.
    node -e 'const fs=require("fs");const p="node_modules/sass-loader/lib/loader.js";let s=fs.readFileSync(p,"utf8");s=s.replace(/require\("node-sass"\)/g,"require(\"sass\")");fs.writeFileSync(p,s);console.log("sass-loader patched to require sass (dart-sass)");' && \
    # build/build.js never calls process.exit() after webpack finishes, so the
    # Node event loop stays busy and npm run build never returns. Force exit so
    # the build step completes instead of hanging until CI's 1h30m timeout.
    node -e 'const fs=require("fs");const p="build/build.js";let s=fs.readFileSync(p,"utf8");if(!s.includes("process.exit(0)")){s=s.replace("    ))\n  })\n})","    ))\n    process.exit(0)\n  })\n})");fs.writeFileSync(p,s);console.log("build.js patched to exit")}else{console.log("build.js already exits")}' && \
    NODE_ENV=production npm run build

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

USER root
COPY --from=builder --chown=568:568 /tmp/src/dist/ /usr/share/nginx/html
COPY --from=builder /tmp/src/LICENSE /usr/share/licenses/stackedit/LICENSE

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config
WORKDIR /usr/share/nginx/html
CMD ["/start.sh"]
