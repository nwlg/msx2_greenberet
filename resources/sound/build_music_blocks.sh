#!/bin/sh
rm -rf basename_*
java -jar ../../tools/PSG_SCC_VGM_packer.jar ./filelist.lst basename 24 60
rm -rf ../basename_*
cp basename_* ../
