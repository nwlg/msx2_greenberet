#!/bin/bash
java -jar ../../tools/BMP16ToRaw.jar test_sprites.bmp
dd if=test_sprites_256x152.raw of=test_sprites_256x152.raw_0 bs=1024 count=16
dd if=test_sprites_256x152.raw of=test_sprites_256x152.raw_1 skip=16 bs=1024 count=3
java -jar ../../tools/BMP16ToRaw.jar tileset_greenberet.bmp_234_8x8Tileset.bmp
cp tileset_greenberet_256x64.raw ../
java -jar ../../tools/Csv2bin.jar untitled.csv untitled.dat
java -cp ../../tools/ UtilTransposeByteData untitled.dat 14
cp maplookuptable8x8.dat ../
cp sprites_attribs_init.dat ../
cp tileset_greenberet_256x64.raw ../
cp untitled.dat_256X14_transposed.dat ../
cp test_sprites_256x152.raw_0 ../
cp test_sprites_256x152.raw_1 ../

