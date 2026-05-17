#!/bin/bash

source /opt/Vivado20252/2025.2/Vivado/settings64.sh

IN_FILE="test_image.jpg"
OUT_FILE="readback.jpg"
ADDR="0x80000000"
TCL_SCRIPT="dma_transfer.tcl"

if [ ! -f "$IN_FILE" ]; then
    echo "Error: $IN_FILE missing."
    exit 1
fi

BYTES=$(stat -c %s "$IN_FILE")
WORDS=$(( (BYTES + 3) / 4 ))

cat <<EOF > $TCL_SCRIPT
connect
targets 3
stop
dow -data $IN_FILE $ADDR
mrd -bin -file $OUT_FILE $ADDR $WORDS
con
exit
EOF

xsct $TCL_SCRIPT

if cmp -s "$IN_FILE" "$OUT_FILE"; then
    echo "PASS: Hardware memory integrity verified."
else
    echo "FAIL: Data corruption detected."
fi

rm $TCL_SCRIPT
