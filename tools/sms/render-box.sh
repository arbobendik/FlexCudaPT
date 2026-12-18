#!/bin/bash
# render-box.sh SCENE.blend render.py-ARGS...: render.sh's box variant (flex-N.incus, RTX 3060 Laptop, 6 GB). One
# headless FCPT render through the box's FIFO GPU queue (/usr/local/bin/gpu-queue, shared by every container), with
# Blender's user resources private to this harness copy (never ~/.config/blender on the box).
# Layout on the box: BOX=~/sms-b holds harness/ (this file, render.py, stats.py), scenes/, fcpt/ (the box-built
# source, fcpt/build/flex.zip), blender-res/ and optix-cache/.
# Example (on the box):
#   ~/sms-b/harness/render-box.sh ~/sms-b/scenes/sms_sphere_ring.blend --backend cuda --mode pt sms --seed 1 \
#       --spp 64 --restir 0 --out '/home/bendik/sms-b/out/ring/{backend}-{mode}-s{seed}.exr'
# INSTALL_FIRST=1: install-box.sh ($BOX/fcpt/build/flex.zip into the same resources) first, inside the same ticket
# (the add-on's enable probes both renderers on the GPU). RENDER_TIMEOUT (seconds, default 300) caps the whole ticket so
# the shared GPU frees up; a killed multi-run ticket can be rerun with --skip-existing.
# Long jobs: nohup render-box.sh ... > LOG 2>&1 < /dev/null &
set -u
HARNESS=$(cd "$(dirname "$0")" && pwd)
BOX=$(dirname "$HARNESS")
QUEUE=/usr/local/bin/gpu-queue
BLENDER=/usr/local/bin/blender
RESOURCES=$BOX/blender-res
export BLENDER_USER_RESOURCES=${BLENDER_USER_RESOURCES:-$RESOURCES}
[ "$BLENDER_USER_RESOURCES" = "$RESOURCES" ] || { echo "render-box.sh: BLENDER_USER_RESOURCES must be $RESOURCES" >&2; exit 2; }
# OptiX's disk cache beside the resources, so compiled modules carry over between tickets
export OPTIX_CACHE_PATH=${OPTIX_CACHE_PATH:-$BOX/optix-cache}
mkdir -p "$OPTIX_CACHE_PATH" "$BLENDER_USER_RESOURCES"
TIMEOUT=${RENDER_TIMEOUT:-300}
[ $# -ge 1 ] && [ -f "$1" ] || { echo "usage: render-box.sh SCENE.blend --backend {cuda,vulkan} --mode {pt,sms}... (--spp N | --seconds S) --seed K... --out OUT.exr (a pattern with {mode} {seed} {backend} for several runs) [--restir 0|1] [--percent P] [--batch B] [--skip-existing]" >&2; exit 2; }
SCENE=$(realpath "$1"); shift
cd "$BOX" || exit 2
ENV=(env -u VIRTUAL_ENV BLENDER_USER_RESOURCES="$BLENDER_USER_RESOURCES" OPTIX_CACHE_PATH="$OPTIX_CACHE_PATH")
FIRST=(); [ "${INSTALL_FIRST:-0}" = 1 ] && FIRST=(bash -c '"$0" && exec "$@"' "$HARNESS/install-box.sh")
exec "$QUEUE" "${FIRST[@]}" timeout "$TIMEOUT" "${ENV[@]}" \
    "$BLENDER" -b "$SCENE" --python-exit-code 1 -P "$HARNESS/render.py" -- "$@"
