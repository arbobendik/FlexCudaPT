#!/bin/bash
# install-box.sh [ZIP]: install.sh's box variant: installs the extension zip (default ~/sms-b/fcpt/build/flex.zip, the
# box build) into the harness's private Blender resources (BOX/blender-res, never ~/.config/blender). Enabling it runs
# both renderers once (device probe), so run it inside a GPU ticket, e.g. on the box:
#   /usr/local/bin/gpu-queue ~/sms-b/harness/install-box.sh
BOX=$(dirname "$(cd "$(dirname "$0")" && pwd)")
ZIP=${1:-$BOX/fcpt/build/flex.zip}
mkdir -p "$BOX/blender-res"
exec env -u VIRTUAL_ENV BLENDER_USER_RESOURCES="$BOX/blender-res" \
    /usr/local/bin/blender -b --command extension install-file -r user_default -e "$ZIP"
