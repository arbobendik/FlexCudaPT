CXXFLAGS ?= -O2 -std=c++20
NVCC ?= nvcc
CUDA_PATH ?= /opt/cuda
OPTIX_PATH ?= .deps/optix
# FlexKernels' version, as the module it generates loads in it alone
SLANG_VERSION := $(shell sed -n 's/^SLANG_VERSION ?= //p' flexkernels/Makefile)
SLANG_PATH ?= flexkernels/.deps/slang-$(SLANG_VERSION)
SLANGC ?= $(SLANG_PATH)/bin/slangc
CPPFLAGS += -I$(CUDA_PATH)/include -I$(OPTIX_PATH)/include
LDLIBS += -L$(CUDA_PATH)/lib64 -lcuda -ldl

build/flex.zip: src/__init__.py src/blender_manifest.toml build/renderer build/renderer-vulkan
	python3 -m zipfile -c $@ $^

build/renderer: src/main.cpp src/loader.h src/shaders/renderer.h build/shaders.h
	$(CXX) $(CPPFLAGS) -Ibuild $(CXXFLAGS) $< -o $@ $(LDLIBS)

build/shaders.h: src/shaders/renderer.cu src/shaders/renderer.h src/shaders/flexkernels/pathtracer.cuh $(SLANGC) \
	$(OPTIX_PATH)/include/optix.h
	mkdir -p build
	$(NVCC) -std=c++20 -ptx -arch=compute_75 --use_fast_math -I$(OPTIX_PATH)/include -I$(SLANG_PATH)/include $< -o build/shaders.ptx
	xxd -i build/shaders.ptx > $@

# The same host on Vulkan, which src/vulkan stands in for CUDA and OptiX on
build/renderer-vulkan: src/main.cpp src/loader.h src/shaders/renderer.h src/vulkan/cuda.h src/vulkan/optix_stubs.h \
	src/vulkan/vector_types.h build/vulkan/shaders.h $(OPTIX_PATH)/include/optix.h
	$(CXX) -Isrc/vulkan -I$(OPTIX_PATH)/include -Ibuild/vulkan $(CXXFLAGS) $< -o $@ -lvulkan

# Under the name of the PTX, which the host loads; shading fills its program's stack before reading it
build/vulkan/shaders.h: src/shaders/renderer.slang src/shaders/renderer.h src/shaders/flexkernels/pathtracer.slang-module \
	$(SLANGC)
	mkdir -p build/vulkan
	$(SLANGC) -warnings-disable 41035 -Isrc/shaders/flexkernels $< -target spirv -o build/vulkan/shaders.spv
	xxd -i -n build_shaders_ptx build/vulkan/shaders.spv > $@

$(SLANGC):
	$(MAKE) -C flexkernels $(SLANGC:flexkernels/%=%)

$(OPTIX_PATH)/include/optix.h:
	git clone --depth 1 --branch v9.1.0 https://github.com/NVIDIA/optix-dev.git $(OPTIX_PATH)

.PHONY: install test clean
install: build/flex.zip  # A running Blender loads the new build within a second
	blender -b --command extension install-file -r user_default -e $<

test: export BLENDER_USER_RESOURCES = $(CURDIR)/build/blender
test: install  # Into the exported resources instead of the user's
	blender -b --python-exit-code 1 -P src/test.py
	blender -b --python-exit-code 1 -P src/parity.py

clean:
	rm -rf build

# FlexKernels' generated files: built by the pinned submodule flexkernels whenever make reads this file for a goal
# other than clean, and copied where the vendored files were. The sub-make runs without this make's flags, so -n
# generates too
FK_FILES := build/cuda/pathtracer.cuh build/cuda/pathtracer.slang-module
ifneq ($(if $(MAKECMDGOALS),$(filter-out clean,$(MAKECMDGOALS)),all),)
FK_GENERATED := $(shell MAKEFLAGS= $(MAKE) -C flexkernels SLANGC=$(abspath $(SLANGC)) $(FK_FILES) >&2 && mkdir -p src/shaders/flexkernels && \
	for f in $(FK_FILES); do cmp -s flexkernels/$$f src/shaders/flexkernels/$${f##*/} || \
	cp flexkernels/$$f src/shaders/flexkernels/ || exit 1; done)
ifneq ($(.SHELLSTATUS),0)
$(error FlexKernels' generation failed)
endif
endif
