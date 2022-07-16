#!/bin/bash
java -jar ../../tools/BMP16ToRaw.jar dashboard.bmp

java -jar ../../tools/BMP16ToRaw.jar test_sprites.bmp
dd if=test_sprites_256x152.raw of=test_sprites_256x152.raw_0 bs=1024 count=16
dd if=test_sprites_256x152.raw of=test_sprites_256x152.raw_1 skip=16 bs=1024 count=3
#java -jar ../../tools/BMP16ToRaw.jar ./tilesets/GB_tileset1.bmp
#java -jar ../../tools/Csv2bin.jar ./tilesets/GB_map1.csv GB_map1.dat
#java -cp ../../tools/ UtilTransposeByteData GB_map1.dat 14

java -jar ../../tools/BMP16ToRaw.jar ./tilesets/GB_tileset4.bmp
java -jar ../../tools/Csv2bin.jar ./tilesets/GB_map4.csv GB_map4.dat
java -cp ../../tools/ UtilTransposeByteData GB_map4.dat 14


cp dashboard_224x31.raw ../

cp maplookuptable8x8.dat ../
cp sprites_attribs_init.dat ../
#cp GB_tileset1_256x56.raw ../
#cp GB_map1.dat_256X14_transposed.dat ../

cp GB_tileset4_256x56.raw ../
cp GB_map4.dat_424X14_transposed.dat ../

cp test_sprites_256x152.raw_0 ../
cp test_sprites_256x152.raw_1 ../

