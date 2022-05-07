#!/bin/bash
java -jar ../../tools/Csv2bin.jar untitled.csv untitled.dat
java -cp ../../tools/ UtilTransposeByteData untitled.dat 14
cp maplookuptable8x8.dat ../
cp sprites_attribs_init.dat ../
cp test_sprites_256x64.raw ../
cp tileset_greenberet_256x64.raw ../
cp untitled.dat_256X14_transposed.dat ../
