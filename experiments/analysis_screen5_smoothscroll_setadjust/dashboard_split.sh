#!/bin/bash
dd if=dashboard_256x192.raw of=dashboard_256x192.raw_0 bs=1024 count=16
dd if=dashboard_256x192.raw of=dashboard_256x192.raw_1 skip=16 bs=1024 count=8
