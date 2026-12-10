#!/usr/bin/make
# =================================================================================================
# Solis documentation generation
# =================================================================================================
SHELL := /bin/bash
.DEFAULT_GOAL := build-doc

ZENSICAL_ARGS?=build
ROOT_DIR:=$(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))

# =================================================================================================
doc.build: doc.zensical

# =================================================================================================
doc.serve: ZENSICAL_ARGS:=serve
doc.serve: doc.zensical

# =================================================================================================
# Sub tasks
# =================================================================================================
doc.zensical:
	@echo "Running zensical"
	@ docker run --rm -it \
		-v ${ROOT_DIR}:/src \
		-p 8000:8000 \
		--entrypoint=/src/b_scripts/zensical_entrypoint.sh \
		zensical/zensical ${ZENSICAL_ARGS}
	@echo "Built documentation"
