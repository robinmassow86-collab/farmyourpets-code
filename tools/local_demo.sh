#!/bin/bash
# Lokale Demo mit Screenshots (statt CI): tools/local_demo.sh -> /tmp/shots
set -u
GODOT="${GODOT:-/tmp/Godot_v4.4.1-stable_linux.x86_64}"
cd /tmp/fyp_build/proj
rm -rf /tmp/shots && mkdir -p /tmp/shots
export SHOT_DIR=/tmp/shots
timeout 900 xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --path . --rendering-driver opengl3 --resolution 1280x720 \
    --write-movie /tmp/shots/demo.avi --fixed-fps 30 -- --demo > /tmp/shots/demo.log 2>&1 || true
rm -f /tmp/shots/demo.avi
ls /tmp/shots | wc -l
grep -E "SCRIPT ERROR" /tmp/shots/demo.log | sort | uniq -c | head
