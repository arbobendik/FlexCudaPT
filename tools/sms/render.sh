#!/bin/bash
# render.sh SCENE.blend render.py-ARGS...: one headless FCPT render through the GPU queue (a ticket, capped at
# 180 s and 16 GiB), with Blender's user resources private to this harness (never ~/.config/blender).
# Example: render.sh /home/bendik/projects/test-scenes/glass.blend --backend cuda --mode sms --spp 64 --seed 1 \
#              --percent 10 --out .agent/sms/out/glass-cuda-sms-1.exr
set -u
HARNESS=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HARNESS/../.." && pwd)  # the workspace: gpu-queue.sh orders agents by the caller's folder under ~/projects
WORK=${SMS_WORK:-$ROOT/.agent/sms}  # outputs, private Blender resources and the OptiX cache
QUEUE=${GPU_QUEUE:-$HOME/projects/flex-cuda-pt/.agent/guard/gpu-queue.sh}
export BLENDER_USER_RESOURCES=${BLENDER_USER_RESOURCES:-$WORK/blender-res}
[ "$BLENDER_USER_RESOURCES" = "$WORK/blender-res" ] || { echo "render.sh: BLENDER_USER_RESOURCES must be $WORK/blender-res" >&2; exit 2; }
# OptiX's disk cache beside the resources, so compiled modules carry over between tickets
export OPTIX_CACHE_PATH=${OPTIX_CACHE_PATH:-$WORK/optix-cache}
mkdir -p "$OPTIX_CACHE_PATH"
[ $# -ge 1 ] && [ -f "$1" ] || { echo "usage: render.sh SCENE.blend --backend {cuda,vulkan} --mode {pt,sms}... (--spp N | --seconds S) --seed K... --out OUT.exr (a pattern with {mode} {seed} {backend} for several runs) [--restir 0|1] [--percent P] [--batch B] [--skip-existing]" >&2; exit 2; }
SCENE=$(realpath "$1"); shift
cd "$ROOT" || exit 2
# Blender without a shell virtualenv's Python (blender-clean.sh's PATH and VIRTUAL_ENV fix), the scene read-only
# INSTALL_FIRST=1: install.sh (build/flex.zip into the same resources) first, inside the same ticket
FIRST=(); [ "${INSTALL_FIRST:-0}" = 1 ] && FIRST=(bash -c '"$0" && exec "$@"' "$HARNESS/install.sh")
exec "$QUEUE" "${FIRST[@]}" env -u VIRTUAL_ENV PATH="$(echo "$PATH" | tr ':' '\n' | grep -v -e /Documents/ -e /venv/ | paste -sd:)" \
    BLENDER_USER_RESOURCES="$BLENDER_USER_RESOURCES" OPTIX_CACHE_PATH="$OPTIX_CACHE_PATH" \
    /usr/bin/blender -b "$SCENE" --python-exit-code 1 -P "$HARNESS/render.py" -- "$@"
