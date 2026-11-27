# rosco_m68k Docker image

A Docker development image containing the rosco_m68k GCC 13/Newlib toolchain,
a generic m68k GCC 13 cross-compiler, vasm and srecord. It provides the same
Linux build environment for local development and CI without installing the
m68k toolchain on the host.

The build and publishing workflow targets `linux/amd64` and `linux/arm64`.
After a multi-platform image is published, Docker selects the host architecture
automatically. Older published tags may contain only `linux/amd64`.

## Included tools

- `m68k-elf-rosco-*`: the rosco_m68k GCC 13/Newlib toolchain
- `m68k-elf-*`: the generic freestanding GCC 13 toolchain and binutils
- `vasm` (all targets)
- `srecord`
- `xosera-copasm`
- Python
- Git, Make and the standard C/C++ build tools

## Pull the published image

```shell
docker pull solderdemon/rosco_m68k:latest
```

For reproducible builds, use a versioned tag or image digest instead of
`latest`:

```shell
docker pull solderdemon/rosco_m68k@sha256:<digest>
```

## Build a project

Run the following command from the root of a project that uses the toolchain:

```shell
docker run --rm \
  --user "$(id -u):$(id -g)" \
  --env HOME=/tmp \
  --volume "$PWD:/workspace" \
  --workdir /workspace \
  solderdemon/rosco_m68k:latest \
  make PROGRAM_BASENAME="$(basename "$PWD")"
```

Using the host UID and GID keeps generated files owned by the current user.
Replace `make` with any build command required by the project.

`PROGRAM_BASENAME` names the generated artifacts after the project directory
(for example, `my-project.bin`) instead of the container working directory
(`workspace.bin`).

## Open an interactive shell

```shell
docker run --rm -it \
  --user "$(id -u):$(id -g)" \
  --env HOME=/tmp \
  --volume "$PWD:/workspace" \
  --workdir /workspace \
  solderdemon/rosco_m68k:latest
```

The image defaults to zsh with startup files disabled. Override the command
with `/bin/bash` if preferred.

## Build and test the image locally

This repository includes convenience Make targets:

```shell
make image
make smoke
make shell
```

The local build defaults to the Docker host architecture. Override the image
name or target platform when necessary:

```shell
make image IMAGE=my-toolchain:dev PLATFORM=linux/amd64
```

## CI and publishing

GitHub Actions builds and smoke-tests both architectures on native runners for every pull request. Pushes to `main` and
tags matching `v*` are published after the test job succeeds.

Publishing requires these repository secrets:

- `DOCKER_USERNAME`
- `DOCKER_TOKEN` (a Docker Hub access token with read and write permissions)

Set the optional repository variable `DOCKER_IMAGE` to publish to a different
Docker Hub repository. Its default is `solderdemon/rosco_m68k`.

The workflow publishes:

- `latest` from the default branch
- the Git tag for tagged releases, for example `v1.0.0`
- a commit tag in the form `sha-<short-sha>`

Published images include BuildKit provenance and an SBOM.

The Dockerfile pins the Ubuntu base image, Homebrew installer script and
rosco-m68k tap and vasm mirror commits. Homebrew itself and packages from Homebrew Core are
still resolved when the image is built, so use a published image digest when
byte-for-byte repeatability is required. Dependency updates are verified by
the smoke-test job.

## License

The Dockerfile and build configuration are licensed under the MIT License.
Software installed in the image remains covered by its respective licenses.
