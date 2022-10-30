#!/bin/bash
set -e             

. ./project_vars.sh
sjasm -s $MEMORY_FILE
#rm -f ${MEMORY_FILE%.*}.lst
sjasm -s $MAIN_FILE


echo "DONE!"

