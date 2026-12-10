# Contributing to the solis building tools

The building tools are hosted on the [SolisForge - solis-build](https://github.com/SolisForge/solis-build)
repository. It provides:

- docker images for building solis packages
- helper script `solis` to build inside the dockers
- helper script to manage the containers on the host

## Docker images

There are currently two docker images implemented:

- `solis-base`: define a basic working environment with python, clang & cmake, setup the helper
script `solis`, the default user, ...
- `solis-core`: inherit from `solis-base` but clones the solis core repositories
    - [`solis_cmake`](https://github.com/SolisForge/solis_cmake): CMake framework
    - [`solis_lib`](https://github.com/SolisForge/solis_lib): core utility library
    - [`solis_datagen`](https://github.com/SolisForge/solis_datagen): provide tools to generate C++ datasets
    - [`solismc-io`](https://github.com/SolisForge/solismc-io): Core IO stack for SolisMC

<div align="center">
``` mermaid
graph LR
    A[solis-base] --> B[solis-core]
    A[solis-base] --> C[solis-dev]
```
</div>

These docker images can be build with make targets (with prefix=`base` or `core`):

```bash
make <prefix>.build
```

Other targets have been added to help maintaining these images:

|        Target        | Description                                              |
| :------------------: | :------------------------------------------------------- |
| `<prefix>.clean-img` | locally remove the docker image                          |
|    `<prefix>.new`    | create a docker container with this image                |
|   `<prefix>.clean`   | delete docker containers with this image                 |
|  `<prefix>.attach`   | launch a bash interpreter into a container of this image |

---

Two additional targets have been implemented for the base image to launch a container with
symlinked scripts & resources inside (instead of a regular copy). This allow live tests inside the
container without having to rebuild the image:

|      Target       | Description                                                       |
| :---------------: | :---------------------------------------------------------------- |
|  `base.new-dev`   | create a `solis-base` container with scripts symlinked            |
| `base.attach-dev` | launch a bash interpreter into a container with symlinked scripts |

## Documentation

The documentation of this repository can be built using the following target:

```bash
make doc.build
```

As we are building the documentation using zensical, we can also use the hot-reload feature using
the following command. It will serve a webserver on [0.0.0.0:8000](http://0.0.0.0:8000)

```bash
make doc.serve
```
