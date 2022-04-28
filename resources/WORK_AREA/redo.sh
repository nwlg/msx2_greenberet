#!/bin/bash
java -jar ../../tools/Csv2bin.jar untitled.csv untitled.dat
java -cp ../../tools/ UtilTransposeByteData untitled.dat 14
