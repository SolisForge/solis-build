# SolisForge build docker image

This repository contains the building scripts for solis applications.

## How to build the image

Run the following command:

```bash
make build
```

## How to create a container

You can create a new instance by running the following command:

```bash
make new
```

If you want you instance to have a particular name:
```bash
make new INSTANCE_NAME=<custom name>
```

## How to attach to a container

While you could directly use the docker command to connect to the container, a handy `attach` target exist to
automatically create (if no container exist already) and run a bash terminal inside the container.