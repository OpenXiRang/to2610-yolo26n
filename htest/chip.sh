#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
O=$(realpath -m "${1:-build/chip}")
rm -rf "$O"
mkdir -p "$O"

YOLO_DIR="../yolo26n"
[ -d "$YOLO_DIR" ] || YOLO_DIR="/tmp/ws/yolo26n"
python3 "$YOLO_DIR/sw/quantize.py" --out "$O" --bits 8
verilator --binary --assert -Wall -Wno-DECLFILENAME   -Mdir "$O/obj" --top-module chip_tb   "$YOLO_DIR/rtl/yolo26n_core.sv" rtl/to2610_yolo26n.sv htest/chip_tb.sv
(cd "$O" && ./obj/Vchip_tb) | tee "$O/chip.log"
grep -q '^PASS to2610-yolo26n:' "$O/chip.log"
