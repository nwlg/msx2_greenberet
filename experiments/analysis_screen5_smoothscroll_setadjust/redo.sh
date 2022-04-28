#!/bin/bash
java -jar ./Csv2bin.jar untitled.csv untitled.dat
java -cp . UtilTransposeByteData untitled.dat 14
