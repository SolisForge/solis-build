# Useful constants
SHELL := /bin/bash
.DEFAULT_GOAL := help

# Define docker images generation functions
CONTAINERS:=base core dev
include b_build/Makefile_docker
$(foreach svc,$(CONTAINERS),$(eval $(call DOCKER_SERVICE_TEMPLATE,$(svc))))

# Define build dependencies to base image
core.build: .base.require-build
dev.build: .base.require-build

# Include additional makefiles
include b_build/Makefile_doc

# =================================================================================================
# Usage
# =================================================================================================
help:
	@echo "Solis development image building script"
	@echo

	$(call DOCKER_SERVICE_DOC,dev)
	$(call DOC_HELP)

# Development targets
	$(call DOCKER_SERVICE_DOC,core)
	$(call DOCKER_SERVICE_DOC,base)

# Dev image
	@echo -e "\nBuild image (dev mode):"
	@echo "----------------------"
	@echo "      base.new-dev: initialize the building container (symlinked scripts)"
	@echo "   base.attach-dev: create a bash terminal inside the docker (symlinked scripts)"



# =================================================================================================
# Base (symlinked folders)
# =================================================================================================
base.new-dev: .base.require-build ## Create a new container with symlinked folders
	@docker run \
		-dit \
		-e HOST_UID=$$(id -u) \
		-e HOST_GID=$$(id -g) \
		-v "$$SSH_AUTH_SOCK:/ssh-agent" \
		-e SSH_AUTH_SOCK=/ssh-agent \
		--name "$(base_INSTANCE)-dev" \
		--hostname "$(base_INSTANCE)-dev" \
		-v ./b_scripts/solis:/usr/lib/python3/dist-packages/solis \
		-v ./b_scripts/bin:/usr/local/bin/solis-build/ \
		-v ./b_scripts/share:/usr/share/solis/ \
		-v ./b_scripts/test_pkg:/data/src/test_pkg/ \
		-v ./b_scripts/.bash_aliases:/home/solis/.bash_aliases \
		$(base_IMAGE)

base.attach-dev: .base.require-instance-dev ## Attach to a container
	@docker start "$(base_INSTANCE)-dev" >/dev/null
	@docker exec -u solis -it "$(base_INSTANCE)-dev" bash


.base.require-instance-dev: ## Target for other target that requires a existant container instance
	@if [[ -z "$$(docker ps -a | grep "$(base_INSTANCE)-dev" || true)" ]]; then \
		echo "No container found, initializing it"; \
		make base.new-dev; \
	fi