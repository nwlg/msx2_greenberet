#!/bin/sh
java -jar ../../tools/psgPacker-1.0-SNAPSHOT-jar-with-dependencies.jar ./list.lst music_psg_block.dat_ 1 60
cd replayer_test
sjasm -s psgbtv.asm
cd ..
cp music_psg_block.dat__0 ../
