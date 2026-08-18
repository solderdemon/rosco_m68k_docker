# syntax=docker/dockerfile:1

FROM ubuntu:24.04@sha256:4fbb8e6a8395de5a7550b33509421a2bafbc0aab6c06ba2cef9ebffbc7092d90

LABEL org.opencontainers.image.source="https://github.com/solderdemon/rosco_m68k_docker" \
      org.opencontainers.image.description="Development image for the rosco_m68k toolchain" \
      org.opencontainers.image.licenses="MIT"

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        git \
        xxd \
        zsh \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/zsh linuxbrew \
    && install -d -o linuxbrew -g linuxbrew /home/linuxbrew/.linuxbrew

USER linuxbrew

ENV PATH="/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin:${PATH}" \
    HOMEBREW_NO_ANALYTICS=1 \
    HOMEBREW_NO_AUTO_UPDATE=1 \
    HOMEBREW_NO_ENV_HINTS=1 \
    HOMEBREW_INSTALL_REF=39a0c068274254a7658fd9761d59bce9d0e2151f \
    ROSCO_TOOLCHAIN_TAP_REF=63061644ff22578df08bbf40645cf482c28260fe

RUN NONINTERACTIVE=1 /bin/bash -c \
        "$(curl -fsSL "https://raw.githubusercontent.com/Homebrew/install/${HOMEBREW_INSTALL_REF}/install.sh")" \
    && touch /home/linuxbrew/.zshrc

# Keep both the generic m68k-elf compiler and the rosco_m68k Newlib compiler.
# The generic kegs are temporarily unlinked while the rosco toolchain is linked,
# then restored so both command prefixes are available in the final image.
RUN brew install python \
    && brew tap rosco-m68k/toolchain \
    && git -C "$(brew --repo rosco-m68k/toolchain)" checkout --detach "${ROSCO_TOOLCHAIN_TAP_REF}" \
    && brew trust rosco-m68k/toolchain \
    && brew install gcc-cross-m68k@13 vasm-all srecord \
    && brew unlink binutils-cross-m68k \
    && brew unlink gcc-cross-m68k@13 \
    && brew unlink vasm-all \
    && brew install rosco-m68k-toolchain@13 \
    && brew link --overwrite binutils-cross-m68k \
    && brew link --overwrite gcc-cross-m68k@13 \
    && brew link --overwrite vasm-all \
    && brew cleanup

# The CLI runs the image with the host UID/GID.  Make Homebrew's prefix
# traversable so that user can execute the toolchain binaries.
USER root
RUN chmod 755 /home/linuxbrew
USER linuxbrew

RUN command -v m68k-elf-gcc \
    && command -v m68k-elf-rosco-gcc \
    && command -v vasmm68k_mot \
    && command -v srec_cat \
    && command -v xosera-copasm \
    && m68k-elf-gcc --version \
    && m68k-elf-rosco-gcc --version

WORKDIR /workspace

CMD ["/bin/zsh", "-f"]
