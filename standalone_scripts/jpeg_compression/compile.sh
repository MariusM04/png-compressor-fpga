#!/bin/bash

# Usage: ./build.sh filename.c
SOURCE_FILE=$1
OUTPUT_NAME="${SOURCE_FILE%.*}"

gcc -o "$OUTPUT_NAME" "$SOURCE_FILE" -lm