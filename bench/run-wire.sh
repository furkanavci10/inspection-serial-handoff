#!/bin/sh
set -eu
mkdir -p build
iverilog -g2005 -s serial_receive_probe -o build/serial-in bench/serial_receive_probe.v
vvp build/serial-in "+wire_case=${1:-1}"
