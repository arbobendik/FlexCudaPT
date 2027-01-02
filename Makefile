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

build/flex.zip: src/__init__.py src/blender_manifest.toml src/hosek_wilkie.npy src/hosek_wilkie.LICENSE build/renderer \
	build/renderer-vulkan build/native $(wildcard build/bluenoise-512x512x32.bin)  # The tensor CI's packaging fetches
	python3 -m zipfile -c $@ $^

# The same tensor of any side on the CPU, by FlexKernels' noise.cpp: test.py's reference for the generation
build/bluenoise: tools/bluenoise.cpp src/shaders/flexkernels/noise.cpp
	mkdir -p build
	$(CXX) -std=c++20 -O2 -fopenmp -ffunction-sections -Wl,--gc-sections -Isrc/shaders/flexkernels \
		-I$(SLANG_PATH)/include $< -o $@

# The helpers that renderer.cu and renderer.slang both include, each header where its functions stood
SHARED := src/shaders/project.h src/shaders/strand.h src/shaders/box.h src/shaders/volume.h src/shaders/outside.h \
	src/shaders/nearest.h src/shaders/seen.h src/shaders/lights.h src/shaders/casters.h src/shaders/connect.h \
	src/shaders/corners.h src/shaders/reuse.h src/shaders/reservoirs.h src/shaders/aim.h \
	src/shaders/switches.h
# What the native programs' helper compiles with NVRTC, which it ships: the renderer's source and the headers it reads
build/native: src/shaders/renderer.cu src/shaders/renderer.h src/shaders/common.h src/shaders/adapter.h \
	src/shaders/adapter.cuh $(SHARED) \
	src/shaders/reuse.cuh src/shaders/flexkernels/pathtracer.cuh src/shaders/flexkernels/regen.cuh \
	src/shaders/flexkernels/wave.cuh src/shaders/flexkernels/bdpt.cuh | $(OPTIX_PATH)/include/optix.h
	rm -rf $@ && mkdir -p $@/flexkernels
	cp $(filter-out %pathtracer.cuh %regen.cuh %wave.cuh %bdpt.cuh,$^) $(SLANG_PATH)/include/slang-cuda-prelude.h \
		$(CUDA_PATH)/include/cuda_fp16.h \
		$(CUDA_PATH)/include/cuda_fp16.hpp $@
	cp -r $(OPTIX_PATH)/include/* $@
	cp src/shaders/flexkernels/pathtracer.cuh src/shaders/flexkernels/regen.cuh src/shaders/flexkernels/wave.cuh \
		src/shaders/flexkernels/bdpt.cuh $@/flexkernels
	cp -L $(CUDA_PATH)/lib64/libnvrtc.so.13 $(CUDA_PATH)/lib64/libnvrtc-builtins.so.13.? $@

# With DLSS where the DLSS SDK's headers are given, as Blender builds it, its runtime the driver's
ifdef DLSS_SDK_ROOT
build/renderer: CPPFLAGS += -DDLSS -I$(DLSS_SDK_ROOT)/include
endif
build/renderer: src/main.cpp src/loader.h src/environment.h src/native.h src/dlss.h src/sortpaths.h \
	src/shaders/renderer.h build/shaders.h
	$(CXX) $(CPPFLAGS) -Ibuild $(CXXFLAGS) -ffp-contract=off $< -o $@ $(LDLIBS)

# The walk's CUDA reads Slang's prelude from the Slang it pins
PTXFLAGS = -std=c++20 -ptx -arch=compute_75 --use_fast_math -rdc=true -I$(OPTIX_PATH)/include -I$(SLANG_PATH)/include
SHADER_SOURCES := src/shaders/renderer.cu src/shaders/renderer.h src/shaders/common.h src/shaders/adapter.h \
	src/shaders/adapter.cuh $(SHARED) \
	src/shaders/reuse.cuh src/shaders/flexkernels/pathtracer.cuh src/shaders/flexkernels/regen.cuh src/shaders/noise.cu \
	src/shaders/flexkernels/wave.cuh src/shaders/flexkernels/bdpt.cuh \
	src/shaders/flexkernels/noise.cuh \
	src/shaders/passes.cu src/shaders/flexkernels/passes.cuh src/shaders/gather.cu src/shaders/sortpaths.cu $(SLANGC) \
	$(OPTIX_PATH)/include/optix.h
# renderer.cu under the macros its variant's name holds
build/%.ptx: $(SHADER_SOURCES)
	mkdir -p build
	$(NVCC) $(PTXFLAGS) $(if $(findstring extended,$*),-DEXTENDED) \
		$(if $(findstring mapped,$*),-DEXTENDED -DMAPPED_CASTERS) \
		$(if $(findstring standin,$*),-DSTANDIN) $(if $(findstring regen,$*),-DREGEN_MODULE) \
		$(if $(findstring wave,$*),-DWAVE_MODULE) $(if $(findstring bdpt,$*),-DBDPT_MODULE) \
		$(if $(findstring occlusion,$*),-DOCCLUSION_STEP) $< -o $@
build/noise.ptx: src/shaders/noise.cu $(SHADER_SOURCES)
	mkdir -p build
	$(NVCC) $(PTXFLAGS) $< -o $@ && printf '\0' >> $@
build/passes.ptx build/gather.ptx build/sortpaths.ptx: build/%.ptx: src/shaders/%.cu $(SHADER_SOURCES)
	mkdir -p build
	$(NVCC) $(filter-out -rdc=true,$(PTXFLAGS)) $< -o $@ && printf '\0' >> $@
PTX := shaders noise
# The reuse passes' own kernels, whole: none of the header's functions they leave uncalled
PTX += passes
# Path regeneration's gather, a module of its own
PTX += gather
# The paths' sort between a wavefront's launches, a module of its own
PTX += sortpaths
PTX += standin extended extended_standin
# The extended program with the derivatives of a caster's mapped normal, of scenes with one alone
PTX += mapped
# The regenerating raygen and walk alone, a module of their own beside each tier's
PTX += regen extended_regen
# The wave raygen and walk alone, a module of its own, compiled by a renderer only when a view's switch asks
PTX += wave extended_wave
# The bidirectional raygen alone, a module of its own, compiled by a renderer only for a bidirectional view
PTX += bdpt extended_bdpt
# Those of scenes with ambient occlusion, whose step calls out of the shading: OptiX copies what calls or traces at each
# of its calls, so that the step in the extended ones made each walk ten times as long in every scene that takes them
PTX += extended_standin_occlusion extended_bdpt_occlusion mapped_standin_occlusion
# A file's bytes as an array of the name and their count, as xxd -i declares them, but left to the assembler: as numbers,
# the shaders took the compiler 12 GB
EMBED = printf 'extern unsigned char $1[];\nunsigned $1_len = %u;\n__asm__(".pushsection .rodata\\n.balign 16\\n$1: \
.incbin \\"$2\\"\\n.popsection");\n' $$(stat -c %s $2)
build/shaders.h: $(PTX:%=build/%.ptx)
	{ $(foreach f,$^,$(call EMBED,$(subst /,_,$(subst .,_,$f)),$f);) } > $@

# The same host on Vulkan, which src/vulkan stands in for CUDA and OptiX on
build/renderer-vulkan: src/main.cpp src/loader.h src/environment.h src/shaders/renderer.h src/vulkan/cuda.h \
	src/vulkan/optix_stubs.h src/vulkan/vector_types.h build/vulkan/shaders.h $(OPTIX_PATH)/include/optix.h
	$(CXX) -Isrc/vulkan -I$(OPTIX_PATH)/include -Ibuild/vulkan $(CXXFLAGS) -ffp-contract=off $< -o $@ -lvulkan

# Under the name of the PTX, which the host loads; shading fills its program's stack before reading it
build/vulkan/shaders.h: src/shaders/renderer.slang src/shaders/renderer.h src/shaders/common.h $(SHARED) \
	src/shaders/flexkernels/pathtracer.slang-module \
	src/shaders/flexkernels/noise-start.spv src/shaders/flexkernels/noise-sweep.spv \
	src/shaders/flexkernels/bdpt/pathtracer.slang-module \
	$(SLANGC)
	mkdir -p build/vulkan
	$(SLANGC) -warnings-disable 41035 -O2 -Isrc/shaders/flexkernels $< -target spirv -o build/vulkan/shaders.spv
	$(SLANGC) -warnings-disable 41035 -O2 -DEXTENDED -Isrc/shaders/flexkernels $< -target spirv -o build/vulkan/extended.spv
	# With the derivatives of a caster's mapped normal, of scenes with one alone
	$(SLANGC) -warnings-disable 41035 -O2 -DEXTENDED -DMAPPED_CASTERS -Isrc/shaders/flexkernels $< -target spirv \
		-o build/vulkan/mapped.spv
	# The temporal round's count and queue alone, the second pipeline's, and its queued shifts and reuse alone, the
	# third's: what each entry reaches
	$(SLANGC) -warnings-disable 41035 -O2 -Isrc/shaders/flexkernels $< -entry queue -target spirv -o build/vulkan/queue.spv
	$(SLANGC) -warnings-disable 41035 -O2 -DEXTENDED -Isrc/shaders/flexkernels $< -entry queue -target spirv \
		-o build/vulkan/extended_queue.spv
	$(SLANGC) -warnings-disable 41035 -O2 -Isrc/shaders/flexkernels $< -entry temporal -target spirv \
		-o build/vulkan/temporal.spv
	$(SLANGC) -warnings-disable 41035 -O2 -DEXTENDED -Isrc/shaders/flexkernels $< -entry temporal -target spirv \
		-o build/vulkan/extended_temporal.spv
	# The bidirectional entry alone, against FlexKernels' bidirectional module, the fourth pipeline's
	$(SLANGC) -warnings-disable 41035 -O2 -DBDPT_ENTRY -Isrc/shaders/flexkernels/bdpt -Isrc/shaders/flexkernels $< \
		-entry bidirectional -target spirv -o build/vulkan/bdpt.spv
	$(SLANGC) -warnings-disable 41035 -O2 -DEXTENDED -DBDPT_ENTRY -Isrc/shaders/flexkernels/bdpt \
		-Isrc/shaders/flexkernels $< -entry bidirectional -target spirv -o build/vulkan/extended_bdpt.spv
	{ $(foreach n,shaders extended mapped queue extended_queue temporal extended_temporal bdpt extended_bdpt, \
		$(call EMBED,build_$n_ptx,build/vulkan/$n.spv);) $(foreach n,start sweep, \
		$(call EMBED,build_noise_$n_spv,src/shaders/flexkernels/noise-$n.spv);) } > $@
	printf '#define build_standin_ptx build_shaders_ptx\n' >> $@ # Its own stand-in: Vulkan has no inlining to undo
	printf '#define build_standin_ptx_len build_shaders_ptx_len\n' >> $@
	printf '#define build_extended_standin_ptx build_extended_ptx\n' >> $@
	printf '#define build_extended_standin_ptx_len build_extended_ptx_len\n' >> $@
	printf '#define build_extended_standin_occlusion_ptx build_extended_ptx\n' >> $@ # Nor of ambient occlusion's
	printf '#define build_extended_standin_occlusion_ptx_len build_extended_ptx_len\n' >> $@
	printf '#define build_mapped_standin_occlusion_ptx build_mapped_ptx\n' >> $@
	printf '#define build_mapped_standin_occlusion_ptx_len build_mapped_ptx_len\n' >> $@
	printf '#define build_extended_bdpt_occlusion_ptx build_extended_bdpt_ptx\n' >> $@
	printf '#define build_extended_bdpt_occlusion_ptx_len build_extended_bdpt_ptx_len\n' >> $@
	# The Scene the shaders read, member by member at renderer.h's offsets
	spirv-dis build/vulkan/shaders.spv -o build/vulkan/shaders.spvasm
	python3 src/vulkan/layout.py build/vulkan/shaders.spvasm $(CXX) -std=c++20 -Isrc -Isrc/vulkan -I$(OPTIX_PATH)/include
	spirv-dis build/vulkan/bdpt.spv -o build/vulkan/bdpt.spvasm
	# and the bidirectional entry's, whose Scene has the members past OptiX's alone, as the Vulkan host lays them out
	python3 src/vulkan/layout.py build/vulkan/bdpt.spvasm $(CXX) -std=c++20 -Isrc -Isrc/vulkan \
		-I$(OPTIX_PATH)/include

$(SLANGC):
	$(MAKE) -C flexkernels $(SLANGC:flexkernels/%=%)

$(OPTIX_PATH)/include/optix.h:
	git clone --depth 1 --branch v9.1.0 https://github.com/NVIDIA/optix-dev.git $(OPTIX_PATH)

.PHONY: install test test-native clean
install: build/flex.zip  # A running Blender loads the new build within a second
	blender -b --command extension install-file -r user_default -e $<

test-native: src/test_native.cpp src/native.h src/shaders/renderer.h  # On the CPU: native programs keyed by step
	@mkdir -p build && $(CXX) $(CXXFLAGS) $(CPPFLAGS) $< -o build/test-native && build/test-native
test: export BLENDER_USER_RESOURCES = $(CURDIR)/build/blender
# Its shaders not into the user's own cache
test: export OPTIX_CACHE_PATH = $(CURDIR)/build/cache
test: install build/bluenoise  # Into the exported resources instead of the user's
	blender -b --python-exit-code 1 -P src/test.py

clean:
	rm -rf build

# FlexKernels' generated files: built by the pinned submodule flexkernels whenever make reads this file for a goal
# other than clean, and copied where the vendored files were. The sub-make runs without this make's flags, so -n
# generates too
FK_FILES := build/cuda-restir/noise-start.spv build/cuda-restir/noise-sweep.spv build/cuda-restir/noise.cpp build/cuda-restir/noise.cuh build/cuda-restir/noise.slang-module build/cuda-restir/passes.cuh build/cuda-restir/pathtracer.cuh build/cuda-restir/pathtracer.slang-module build/cuda-restir/regen.cuh build/cuda-restir/wave.cuh build/cuda-restir/bdpt.cuh build/cuda-bdpt/pathtracer.slang-module build/cuda-bdpt/noise.slang-module
ifneq ($(if $(MAKECMDGOALS),$(filter-out clean,$(MAKECMDGOALS)),all),)
FK_GENERATED := $(shell MAKEFLAGS= $(MAKE) -C flexkernels SLANGC=$(abspath $(SLANGC)) $(FK_FILES) >&2 && \
	mkdir -p src/shaders/flexkernels/bdpt && for f in $(FK_FILES); do d=src/shaders/flexkernels/; \
	[ "$${f#build/cuda-bdpt/}" = "$$f" ] || d=$${d}bdpt/; \
	cmp -s flexkernels/$$f $$d$${f##*/} || cp flexkernels/$$f $$d || exit 1; done)
ifneq ($(.SHELLSTATUS),0)
$(error FlexKernels' generation failed)
endif
endif
