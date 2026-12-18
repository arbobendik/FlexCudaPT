#!/bin/bash
# install.sh [ZIP]: installs the extension zip (default the workspace's build/flex.zip) into the harness's private
# Blender resources. Enabling it runs both renderers once (device probe): run it inside a GPU ticket, e.g.
#   cd WORKSPACE && $GPU_QUEUE tools/sms/install.sh
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
WORK=${SMS_WORK:-$ROOT/.agent/sms}
ZIP=${1:-$ROOT/build/flex.zip}
mkdir -p "$WORK/blender-res"
exec env -u VIRTUAL_ENV BLENDER_USER_RESOURCES="$WORK/blender-res" \
    /usr/bin/blender -b --command extension install-file -r user_default -e "$ZIP"
