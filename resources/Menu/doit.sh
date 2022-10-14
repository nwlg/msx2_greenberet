#!/bin/bash
java -jar ../../tools/BMP16ToRaw.jar GBeretMenu.bmp
dd if=GBeretMenu_256x192.raw of=GBeretMenu_256x192.raw_0 bs=1024 count=16
dd if=GBeretMenu_256x192.raw of=GBeretMenu_256x192.raw_1 skip=16 bs=1024 count=8
cp GBeretMenu.pal GBeretMenu_256x192.raw_0 GBeretMenu_256x192.raw_1 ../
cp GBeretMenu.pal ../
