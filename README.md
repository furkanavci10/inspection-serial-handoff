# 串口板的线路占用与持久队列输入

接线和公开字段见 [板卡接口](板卡接口.md)。在安装 Icarus Verilog 11.0 的环境中运行 `sh bench/run.sh 1`、`sh bench/run.sh 2`、`sh bench/run.sh 3`。脚本将外设来件和握手波形写入 `build/source.vcd`。

`sh bench/run-durable.sh 1` 和 `sh bench/run-durable.sh 2` 分别在串口末位停止之后检查外部持久接口有无确认。随后在新连接上再次送入旧连接的确认来件，身份和时间点可从波形核对。外部的完成线由夹具驱动。
