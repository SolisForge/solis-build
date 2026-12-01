IMAGE_NAME:=solis-build
INSTANCE_NAME?=solis-dev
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
	@docker start solis-dev >/dev/null
	@docker exec -it solis-dev bash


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
