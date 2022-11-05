#!/bin/bash
java -jar ../../tools/BMP16ToRaw.jar GBeretOpening.bmp
dd if=GBeretOpening_256x192.raw of=GBeretOpening_256x192.raw_0 bs=1024 count=16
dd if=GBeretOpening_256x192.raw of=GBeretOpening_256x192.raw_1 skip=16 bs=1024 count=8
cp GBeretOpening.pal GBeretOpening_256x192.raw_0 GBeretOpening_256x192.raw_1 ../
