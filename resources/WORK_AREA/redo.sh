#!/bin/bash
java -jar ../../tools/BMP16ToRaw.jar dashboard.bmp

java -jar ../../tools/BMP16ToRaw.jar credits.bmp
#dd if=credits_256x768.raw of=credits_256x768.raw_0 		   bs=1024 count=16
#dd if=credits_256x768.raw of=credits_256x768.raw_1 skip=16 bs=1024 count=16
#dd if=credits_256x768.raw of=credits_256x768.raw_2 skip=32 bs=1024 count=16
#dd if=credits_256x768.raw of=credits_256x768.raw_3 skip=48 bs=1024 count=16
#dd if=credits_256x768.raw of=credits_256x768.raw_4 skip=64 bs=1024 count=16
#dd if=credits_256x768.raw of=credits_256x768.raw_5 skip=80 bs=1024 count=16


java -jar ../../tools/BMP16ToRaw.jar branding.bmp
dd if=branding_256x156.raw of=branding_256x156.raw_0 bs=1024 count=16
dd if=branding_256x156.raw of=branding_256x156.raw_1 skip=16384 bs=1 count=3584

java -jar ../../tools/BMP16ToRaw.jar intermissions.bmp
dd if=intermissions_256x144.raw of=intermissions_256x144.raw_0 bs=1024 count=16
dd if=intermissions_256x144.raw of=intermissions_256x144.raw_1 skip=16384 bs=1 count=2048

java -jar ../../tools/BMP16ToRaw.jar test_sprites.bmp
dd if=test_sprites_256x192.raw of=test_sprites_256x192.raw_0 bs=1024 count=16
dd if=test_sprites_256x192.raw of=test_sprites_256x192.raw_1 skip=16384 bs=1 count=8192

java -jar ../../tools/BMP16ToRaw.jar ./tilesets/GB_tileset1.bmp
java -jar ../../tools/Csv2bin.jar ./tilesets/GB_map1.csv GB_map1.dat
java -cp ../../tools/ UtilTransposeByteData GB_map1.dat 14

java -jar ../../tools/BMP16ToRaw.jar ./tilesets/GB_tileset2.bmp
java -jar ../../tools/Csv2bin.jar ./tilesets/GB_map2.csv GB_map2.dat
java -cp ../../tools/ UtilTransposeByteData GB_map2.dat 14


java -jar ../../tools/BMP16ToRaw.jar ./tilesets/GB_tileset3.bmp
java -jar ../../tools/Csv2bin.jar ./tilesets/GB_map3.csv GB_map3.dat
java -cp ../../tools/ UtilTransposeByteData GB_map3.dat 14


java -jar ../../tools/BMP16ToRaw.jar ./tilesets/GB_tileset4.bmp
java -jar ../../tools/Csv2bin.jar ./tilesets/GB_map4.csv GB_map4.dat
java -cp ../../tools/ UtilTransposeByteData GB_map4.dat 14


cp dashboard_224x31.raw ../

cp credits_256x704.raw ../
#cp credits_256x768.raw_0 ../
#cp credits_256x768.raw_1 ../
#cp credits_256x768.raw_2 ../
#cp credits_256x768.raw_3 ../
#cp credits_256x768.raw_4 ../
#cp credits_256x768.raw_5 ../

cp branding_256x156.raw_0 ../
cp branding_256x156.raw_1 ../
cp branding.pal ../

cp intermissions_256x144.raw_0 ../
cp intermissions_256x144.raw_1 ../
cp intermissions.pal ../

cp maplookuptable8x8.dat ../
cp sprites_attribs_init.dat ../

cp GB_tileset1_256x64.raw ../
cp GB_map1.dat_256X14_transposed.dat ../

cp GB_tileset2_256x64.raw ../
cp GB_map2.dat_408X14_transposed.dat ../

cp GB_tileset3_256x64.raw ../
cp GB_map3.dat_344X14_transposed.dat ../

cp GB_tileset4_256x64.raw ../
cp GB_map4.dat_424X14_transposed.dat ../

cp test_sprites_256x192.raw_0 ../
cp test_sprites_256x192.raw_1 ../

