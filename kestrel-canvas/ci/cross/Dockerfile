# Public tooling only. No Microsoft SDK or CRT files in any image layer.
FROM ubuntu:24.04
ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git cmake ninja-build clang-20 lld-20 llvm-20 \
    make gcc g++ pkg-config python3 unzip zip tar xz-utils time \
    libicu74 libssl3t64 libgssapi-krb5-2 libunwind8 zlib1g libcurl4t64 \
    && rm -rf /var/lib/apt/lists/*
ENV PATH="/usr/lib/llvm-20/bin:/usr/local/bin:/usr/bin:/bin"
# Ubuntu's versioned LLVM packages may omit the unversioned driver aliases.
# clang and lld select their Windows-compatible driver from argv[0].
RUN set -eux; \
    if ! command -v clang-cl; then ln -s "$(command -v clang-20)" /usr/local/bin/clang-cl; fi; \
    if ! command -v lld-link; then ln -s "$(command -v lld-20)" /usr/local/bin/lld-link; fi; \
    for tool in llvm-lib llvm-rc llvm-mt; do \
      if ! command -v "$tool"; then ln -s "$(command -v "$tool-20")" "/usr/local/bin/$tool"; fi; \
    done; \
    clang-cl --version; lld-link --version
RUN set -eux; \
    curl -fL --retry 3 https://github.com/Jake-Shadle/xwin/releases/download/0.10.0/xwin-0.10.0-x86_64-unknown-linux-musl.tar.gz -o /tmp/xwin.tgz; \
    echo 'd870eb4b2f390878af6da1ccd3cf321d22fcb72720984853b4be732ae597fc88  /tmp/xwin.tgz' | sha256sum -c -; \
    tar -xzf /tmp/xwin.tgz -C /usr/local/bin --strip-components=1 --wildcards '*/xwin'; \
    curl -fL --retry 3 https://github.com/mozilla/sccache/releases/download/v0.10.0/sccache-v0.10.0-x86_64-unknown-linux-musl.tar.gz -o /tmp/sccache.tgz; \
    echo '1fbb35e135660d04a2d5e42b59c7874d39b3deb17de56330b25b713ec59f849b  /tmp/sccache.tgz' | sha256sum -c -; \
    tar -xzf /tmp/sccache.tgz -C /usr/local/bin --strip-components=1 --wildcards '*/sccache'; \
    curl -fL --retry 3 https://github.com/PowerShell/PowerShell/releases/download/v7.4.13/powershell-7.4.13-linux-x64.tar.gz -o /tmp/pwsh.tgz; \
    echo '59e5df675dacbfe45374c32c1bf2480168a33243423c9b19252d0476fd1b748c  /tmp/pwsh.tgz' | sha256sum -c -; \
    mkdir -p /opt/pwsh; tar -xzf /tmp/pwsh.tgz -C /opt/pwsh; chmod +x /opt/pwsh/pwsh; ln -s /opt/pwsh/pwsh /usr/local/bin/pwsh; \
    rm /tmp/*.tgz; clang-cl --version; lld-link --version; xwin --version; sccache --version; pwsh -NoProfile -Command '$PSVersionTable.PSVersion'
LABEL org.opencontainers.image.source="https://github.com/v0ntr3n/effective-enigma"
WORKDIR /work
