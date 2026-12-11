#!/bin/sh
set -eu
mkdir -p build
iverilog -g2005 -s durable_port_probe -o build/durable bench/durable_port_probe.v
vvp build/durable "+durable_case=${1:-1}"
