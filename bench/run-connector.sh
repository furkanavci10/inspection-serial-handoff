#!/bin/sh
set -eu
mkdir -p build
iverilog -g2005 -s connector_handoff_tb -o build/connector-handoff bench/connector_handoff_tb.v
vvp build/connector-handoff +handoff="${1:-1}"
