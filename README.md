# 串口板的线路占用与持久队列输入

接线和公开字段见 [板卡接口](板卡接口.md)。在安装 Icarus Verilog 11.0 的环境中运行 `sh bench/run.sh 1`、`sh bench/run.sh 2`、`sh bench/run.sh 3`。脚本将外设来件和握手波形写入 `build/source.vcd`。

`sh bench/run-durable.sh 1` 和 `sh bench/run-durable.sh 2` 分别在串口末位停止之后检查外部持久接口有无确认。随后在新连接上再次送入旧连接的确认来件，身份和时间点可从波形核对。外部的完成线由夹具驱动。

`sh bench/run.sh 4` 在同一连续使能内驱动两组高速诊断和两次退让后的状态响应的等长字节。它测量线上的 6424 拍物理占用，内部业务数据由台架生成。

`sh bench/run-wire.sh 1`、`sh bench/run-wire.sh 2`、`sh bench/run-wire.sh 3` 对应已有线上格式的换速请求、旧连接确认和新连接的诊断请求。每个十六进制文件按时间顺序提供线缆字节，夹具检查发送端 CRC 后把字节按 8N1 驱到引脚。波形在 `build/serial-in.vcd`。

两类维修接头的时钟接到 iCE40HX8K-CT256 的 F9 和 K9。安装 Yosys 0.23、nextpnr-ice40 0.4、Icarus Verilog 11.0 后执行 `sh bench/replay-synthesized.sh`。该入口布线时钟接线样本，并用同一综合产物复跑旁路时钟停止、系统时钟持续运行和旁路恢复。

Yosys 的离线求解器可通过脚本 bench/check-sat-tool.sh 检查。这个独立保持寄存器只用于核对工具，未包含产品行为。
`sh bench/run-connector.sh 1` 与 `2` 模拟已带片票的两个不同旁路请求。第二个工况在首请求被接纳后立即停钟，示波记录主域诊断片仍完成、后续新片才收到新请求。夹具是现场刺激和片尾参考，未替控制器起答。
