#!/bin/bash

# Source Xilinx Environment
source /opt/Vivado20252/2025.2/Vivado/settings64.sh

IN_FILE="test_image.jpg"
OUT_FILE="readback.jpg"
ADDR="0x80000000"
TCL_SCRIPT="dma_transfer.tcl"

if [ ! -f "$IN_FILE" ]; then
    echo "Error: $IN_FILE missing."
    exit 1
fi

# Clean old readback to ensure we aren't comparing against old data
rm -f "$OUT_FILE"

BYTES=$(stat -c %s "$IN_FILE")
WORDS=$(( (BYTES + 3) / 4 ))

# Create a more robust TCL script
cat <<EOF > $TCL_SCRIPT
connect
targets 3
# Catch the stop error if already stopped
catch {stop}
# Wait a moment for the bus to settle
after 100
puts "Downloading data..."
dow -data $IN_FILE $ADDR
puts "Reading back data..."
mrd -bin -file $OUT_FILE $ADDR $WORDS
# Resume if needed
catch {con}
exit
EOF

xsct $TCL_SCRIPT

if [ ! -f "$OUT_FILE" ]; then
    echo "FAIL: Readback file was not created. Check JTAG connection."
elif cmp -s "$IN_FILE" "$OUT_FILE"; then
    echo "PASS: Hardware memory integrity verified."
else
    echo "FAIL: Data corruption detected."
    # Optional: show where it differs
    # cmp -l "$IN_FILE" "$OUT_FILE" | head -n 5
fi

rm $TCL_SCRIPT
