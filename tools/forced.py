# forced.py ADAPTER CUH: fails naming each static function adapter.h forces inline after FlexKernels' include, whose
# Slang-generated name and parameter types the vendored CUDA no longer defines, its forcing otherwise lost silently
import re, sys
declared = open(sys.argv[1]).read().split('#include "flexkernels/pathtracer.cuh"')[1].split('#endif')[0]
source = re.sub(r'\s+', ' ', open(sys.argv[2]).read())
types = lambda params: [re.sub(r'\s*\w+$', '', p.strip()).replace(' ', '') for p in params.split(',') if p.strip()]
forced = re.findall(r'static __device__ __forceinline__ .+? (\w+)\((.*?)\);', declared)
defined = lambda name: re.findall(r'static __device__ [^;{(]*\b' + name + r' ?\(([^)]*)\) ?\{', source)
stale = [name for name, params in forced if not any(types(p) == types(params) for p in defined(name))]
sys.exit(f'forced.py: {sys.argv[2]} defines no {", ".join(stale)} as adapter.h declares' if stale else 0)
