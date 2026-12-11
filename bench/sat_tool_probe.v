module sat_tool_probe (
    input clk,
    input signal,
    input enable,
    output reg stored,
    output reg past_enable
);
    always @(posedge clk) begin
        past_enable <= enable;
        if (enable)
            stored <= signal;
    end
endmodule
