IMAGE_NAME:=solis-build
CORE_IMAGE_NAME:=solis-core
INSTANCE_NAME?=solis-dev
CORE_INSTANCE_NAME?=solis-core-dev
INSTANCE_DEV_NAME=$(INSTANCE_NAME)-test
SHELL := /bin/bash
.DEFAULT_GOAL := help


# =================================================================================================
# Usage
# =================================================================================================

help:
	@echo "Solis development image building script"
	@echo
# Base image
	@echo "Build image:"
	@echo "------------"
	@echo "        build: build the $(IMAGE_NAME) image"
	@echo "        clean: remove $(IMAGE_NAME) containers"
	@echo "  clean-image: remove $(IMAGE_NAME) images"
	@echo "          new: initialize the building container"
	@echo "       attach: create a bash terminal inside the docker"

# Dev image
	@echo -e "\nBuild image (dev mode):"
	@echo "----------------------"
	@echo "      new-dev: initialize the building container (symlinked scripts)"
	@echo "   attach-dev: create a bash terminal inside the docker (symlinked scripts)"

# Solis core build image
	@echo
	@echo "Solis core packages:"
	@echo "--------------------"
	@echo "       attach-core: create a bash terminal inside the docker"
	@echo "        build-core: build the image to work in the core packages"
	@echo "        clean-core: remove solis-build containers"
	@echo "  clean-image-core: remove solis-build images"
	@echo "          new-core: initialize the building container"


# =================================================================================================
# Base image targets
# =================================================================================================

# Build the docker image
build: clean
	@docker build -t "ghcr.io/solisforge/$(IMAGE_NAME)" -f Dockerfile.base "$$(pwd)"

clean: ## Clean existing containers
	@while read -r container; do \
		[[ -z "$$container" ]] && continue; \
		uid="$$(echo $$container | cut -d ' ' -f 1)"; \
		echo "Deleting $${uid}"; \
		docker stop "$$uid" -t 2 >/dev/null; \
		docker rm "$$uid">/dev/null; \
	done <<< "$$(docker ps -a | grep "$(IMAGE_NAME)" || true )"

clean-image: ## Clean existing image
	@docker image rm "$(IMAGE_NAME)"

# Create a new container
new: .require-build
	@docker run \
		-dit \
		--name "$(INSTANCE_NAME)" \
		--hostname "$(INSTANCE_NAME)" \
		$(IMAGE_NAME)

# Attach to a container
attach: .require-instance
	@docker start "$(INSTANCE_NAME)" >/dev/null
	@docker exec -it "$(INSTANCE_NAME)" bash


# =================================================================================================

# Create a new container
new-dev: .require-build
# Clear CMake cached files

	@docker run \
		-dit \
		--name "$(INSTANCE_DEV_NAME)" \
		--hostname "$(INSTANCE_DEV_NAME)" \
		-v ./b_scripts/solis:/usr/lib/python3/dist-packages/solis \
		-v ./b_scripts/bin:/usr/local/bin/solis-build/ \
		-v ./b_scripts/share:/usr/share/solis/ \
		-v ./b_scripts/test_pkg:/data/src/test_pkg/ \
		$(IMAGE_NAME)

# Attach to a container
attach-dev: .require-instance-dev
	@docker start "$(INSTANCE_DEV_NAME)" >/dev/null
	@docker exec -it "$(INSTANCE_DEV_NAME)" bash


# =================================================================================================
# Core packages image targets
# =================================================================================================

# Build the docker image for core packages
build-core: clean-core build
	@docker build -t "ghcr.io/solisforge/$(CORE_IMAGE_NAME)" -f Dockerfile.core "$$(pwd)"

clean-core: ## Clean existing containers  for core packages
	@while read -r container; do \
		[[ -z "$$container" ]] && continue; \
		uid="$$(echo $$container | cut -d ' ' -f 1)"; \
		echo "Deleting $${uid}"; \
		docker stop "$$uid" -t 2 >/dev/null; \
		docker rm "$$uid">/dev/null; \
	done <<< "$$(docker ps -a | grep "$(CORE_IMAGE_NAME)" || true )"

clean-image-core: ## Clean existing image for core packages
	@docker image rm "$(CORE_IMAGE_NAME)"

# Create a new container for core packages
new-core: .require-build-core
	@docker run \
		-dit \
		--name "$(CORE_INSTANCE_NAME)" \
		--hostname "$(CORE_INSTANCE_NAME)" \
		$(CORE_IMAGE_NAME)

# Attach to a container for core packages
attach-core: .require-instance-core
	@docker start "$(CORE_INSTANCE_NAME)" >/dev/null
	@docker exec -it "$(CORE_INSTANCE_NAME)" bash


# =================================================================================================
# Build dependencies
# =================================================================================================

# Target for other target that requires a built image
.require-build:
	@if [[ -z "$$(docker images | grep "$(IMAGE_NAME)" || true)" ]]; then \
		echo "No image found, building it"; \
		make build; \
	fi

# Target for other target that requires a existant container instance
.require-instance:
	@if [[ -z "$$(docker ps -a | grep "$(INSTANCE_NAME)" || true)" ]]; then \
		echo "No container found, initializing it"; \
		make new; \
	fi

# Target for other target that requires a existant container instance
.require-instance-dev:
	@if [[ -z "$$(docker ps -a | grep "$(INSTANCE_DEV_NAME)" || true)" ]]; then \
		echo "No container found, initializing it"; \
		make new-dev; \
	fi


# Target for other target that requires a built image
.require-build-core:
	@if [[ -z "$$(docker images | grep "$(CORE_IMAGE_NAME)" || true)" ]]; then \
		echo "No image found, building it"; \
		make build-core; \
	fi

# Target for other target that requires a existant container instance
.require-instance-core:
	@if [[ -z "$$(docker ps -a | grep "$(CORE_INSTANCE_NAME)" || true)" ]]; then \
		echo "No container found, initializing it"; \
		make new-core; \
	fi