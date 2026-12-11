`timescale 1ns/1ps
module bench_source;
    reg sys_clk=0;
    reg tx=1, oe=0, side_status=0, queue_commit=0, reset=0;
    integer mode, divider, i, j, frames, edge_count=0;
    reg [15:0] record_no=16'hfff8;
    always #5 sys_clk=~sys_clk;
    task emit;
        input [7:0] value;
        integer j;
        begin
            tx=0;
            repeat (divider) @(negedge sys_clk);
            for (j=0;j<8;j=j+1) begin
                tx=value[j];
                repeat (divider) @(negedge sys_clk);
            end
            tx=1;
            repeat (divider) @(negedge sys_clk);
        end
    endtask
    always @(posedge sys_clk) if (oe) edge_count=edge_count+1;
    initial begin
        if (!$value$plusargs("case=%d",mode)) $finish_and_return(1);
        $dumpfile("build/source.vcd");
        $dumpvars(1,bench_source);
        divider=mode==1?32:16;
        @(negedge sys_clk);
        oe=1;
        repeat (3) @(negedge sys_clk);
        frames=mode==4 ? 4 : 1;
        for(j=0;j<frames;j=j+1) begin
            for (i=0;i<(mode==1?8:10);i=i+1) begin
                side_status=(mode!=1 && i==4 && j%2==0);
                emit(i[7:0] ^ 8'h34 ^ j[7:0]);
            end
            if(mode==4 && j<3) repeat(6) @(negedge sys_clk);
        end
        repeat (3) @(negedge sys_clk);
        oe=0;
        if (edge_count != (mode==1 ? 2566 : (mode==4 ? 6424 : 1606))) $finish_and_return(2);
        repeat (44) @(negedge sys_clk);
        reset=mode==3;
        queue_commit=mode!=3;
        $display("case=%0d driven_clocks=%0d record=%04x reset_before_external_done=%0d",
                 mode,edge_count,record_no,reset);
        $finish;
    end
endmodule
