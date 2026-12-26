#!/bin/sh
# Malt den Bogen mit allen Zeichen der Anzeige neu (assets/ui/zeichen.res). Nötig nach jeder neuen Funktion der Pistole
cd "$(dirname "$0")/.." && F=$(godot --headless --path . --check-only --script tools/zeichen.gd 2>&1 | grep -A1 "Parse Error" | head -6); [ -n "$F" ] && echo "$F" && exit 1
timeout 100 xvfb-run -a -s "-screen 0 1280x1280x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy res://tools/zeichen.tscn 2>&1 | grep -E "Info|ERROR|at: .*(tools|scripts)"
