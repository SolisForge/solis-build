IMAGE_NAME:=solis-build
INSTANCE_NAME?=solis-dev
INSTANCE_DEV_NAME=$(INSTANCE_NAME)-test
SHELL := /bin/bash
.DEFAULT_GOAL := help

FORCE ?= 0


# ===========================================================================================================
# Usage
# ===========================================================================================================

help:
	@echo "Solis development image building script"
	@echo
	@echo "Usage:"
	@echo "       attach: create a bash terminal inside the docker"
	@echo "        build: build the image"
	@echo "        clean: remove solis-build containers"
	@echo "  clean-image: remove solis-build images"
	@echo "          new: initialize the building container"

# ===========================================================================================================
# Commands
# ===========================================================================================================

# Build the docker image
build: clean
	@docker build -t $(IMAGE_NAME) .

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


# ===========================================================================================================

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



# ===========================================================================================================
# Build dependencies
# ===========================================================================================================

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
