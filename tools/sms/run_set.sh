#!/bin/bash
# run_set.sh NAME SCENE BACKEND MODE SPP SEEDS_PER_TICKET SEED...: renders SCENE in MODE at SPP for every SEED, a few seeds
# per GPU ticket (render.sh, --skip-existing), until every EXR exists or ATTEMPTS tickets in a row added none.
# Outputs: runs/NAME/{backend}-{mode}-s{seed}.exr (+ .json); the log runs/NAME/run_set.log with pasted dates.
set -u
HARNESS=$(cd "$(dirname "$0")" && pwd)
WORK=${SMS_WORK:-$(cd "$HARNESS/../.." && pwd)/.agent/sms}
NAME=$1 SCENE=$2 BACKEND=$3 MODE=$4 SPP=$5 PER=$6; shift 6; SEEDS=("$@")
ATTEMPTS=3
OUT=$WORK/runs/$NAME; mkdir -p "$OUT"; LOG=$OUT/run_set.log
missing() { for s in "${SEEDS[@]}"; do [ -f "$OUT/$BACKEND-$MODE-s$s.exr" ] || echo "$s"; done; }
fails=0
while :; do
    todo=($(missing)); [ ${#todo[@]} = 0 ] && break
    batch=("${todo[@]:0:$PER}")
    echo "$(date) ticket $NAME $BACKEND $MODE spp=$SPP seeds=${batch[*]}" >> "$LOG"
    "$HARNESS/render.sh" "$SCENE" --backend "$BACKEND" --mode "$MODE" --spp "$SPP" --restir 0 --seed "${batch[@]}" \
        --skip-existing --out "$OUT/{backend}-{mode}-s{seed}.exr" >> "$LOG" 2>&1
    echo "$(date) ticket rc=$?" >> "$LOG"
    left=($(missing)); [ ${#left[@]} = ${#todo[@]} ] && fails=$((fails + 1)) || fails=0
    [ $fails -ge $ATTEMPTS ] && { echo "$(date) giving up: ${left[*]}" >> "$LOG"; exit 1; }
done
echo "$(date) done $NAME $BACKEND $MODE" >> "$LOG"
