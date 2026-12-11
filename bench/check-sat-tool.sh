#!/bin/sh
set -eu
mkdir -p build
yosys -Q -p 'read_verilog bench/sat_tool_probe.v; prep -top sat_tool_probe; sat -seq 3 -set-at 1 enable 1 -set-at 1 signal 1 -set-at 2 enable 0 -prove stored 1 -prove-skip 1 -verify' > build/sat-tool.log
grep 'SUCCESS' build/sat-tool.log
