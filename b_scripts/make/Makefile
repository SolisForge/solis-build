#!/bin/bash
# =================================================================================================
# Generic docker targets implementation
# =================================================================================================

GITHUB_USER?=$$USER

# Docker service generation
define DOCKER_SERVICE_TEMPLATE

$(1)_IMAGE_NAME:=solis-$(1)
$(1)_IMAGE:=ghcr.io/solisforge/$$($(1)_IMAGE_NAME)
$(1)_INSTANCE:=solis-$(1)

.PHONY: $(1).build $(1).new $(1).attach $(1).clean $(1).clean-image $(1).publish .$(1).require-build .$(1).require-instance

# =================================================================================================
# $(1) image / container building
# =================================================================================================
$(1).build: $(1).clean
	@docker build --ssh default -t "$$($(1)_IMAGE)" -f Dockerfile.$(1) "$$$$(pwd)"

$(1).new: .$(1).require-build
	@docker run \
		-dit \
		-e HOST_UID=$$$$(id -u) \
		-e HOST_GID=$$$$(id -g) \
		-v "$$$$SSH_AUTH_SOCK:/ssh-agent" \
		-e SSH_AUTH_SOCK=/ssh-agent \
		--name "$$($(1)_INSTANCE)" \
		--hostname "$$($(1)_INSTANCE)" \
		$$($(1)_IMAGE)

$(1).attach: .$(1).require-instance
	@docker start "$$($(1)_INSTANCE)" >/dev/null
	@docker exec -u solis -it "$$($(1)_INSTANCE)" bash


# =================================================================================================
# $(1) cleaning
# =================================================================================================
$(1).clean: ## Clean existing containers of $(1) image
	@while read -r container; do \
		[[ -z "$$$$container" ]] && continue; \
		uid="$$$$(echo $$$$container | cut -d ' ' -f 1)"; \
		echo "Deleting $$$${uid}"; \
		docker stop "$$$$uid" -t 2 >/dev/null; \
		docker rm "$$$$uid">/dev/null; \
	done <<< "$$$$(docker ps -a | grep "$$($(1)_IMAGE)" || true )"

$(1).clean-image: ## Clean the existing $(1) image
	@docker image rm "$$($(1)_IMAGE)"


# =================================================================================================
# $(1) utils
# =================================================================================================
$(1).publish: $(1).build
	@b_scripts/make/publish_image.sh "ghcr.io/solisforge/$$($(1)_IMAGE)" -u "$(GITHUB_USER)"


# =================================================================================================
# $(1) resource requirements
# =================================================================================================
.$(1).require-build: ## Target for other target that requires a built image
	@if [[ -z "$$$$(docker images | grep "$$($(1)_IMAGE)" || true)" ]]; then \
		echo "No image $$($(1)_IMAGE) found, building it"; \
		make $(1).build; \
	fi

.$(1).require-instance: ## Target for other target that requires a existant container instance
	@if [[ -z "$$$$(docker ps -a | grep "$$($(1)_INSTANCE)" || true)" ]]; then \
		echo "No container found, initializing it"; \
		make $(1).new; \
	fi

endef

# Documentation generation
define DOCKER_SERVICE_DOC
	@echo "$(1) image:"
	@echo "------------"
	@echo "        $(1).build: build the '$($(1)_IMAGE_NAME)' image"
	@echo "        $(1).clean: remove '$($(1)_IMAGE_NAME)' containers"
	@echo "  $(1).clean-image: remove '$($(1)_IMAGE_NAME)' images"
	@echo "          $(1).new: initialize the building container"
	@echo "       $(1).attach: create a bash terminal inside the docker"
endef