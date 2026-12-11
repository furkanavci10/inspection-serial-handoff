`timescale 1ns/1ps
module connector_handoff_tb;
    reg sys_clk=0, lane_clk=0, running=1;
    reg [15:0] request_id=0, fragment_ticket=0, arm_ticket=0;
    reg request_valid=0, request_ready=1, connector_present=1, tx=1, driver_en=0, arm_valid=0;
    integer mode, cycle=0, captures=0;
    integer first_capture=-1, second_capture=-1, cutoff=-1, end_edge=-1, gap=0, replay_at=-1;
    integer bit_index, byte_index;
    reg still_stopped_at_end=0;
    reg [7:0] diagnostic [0:9];
    reg [7:0] following [0:9];
    reg [15:0] last_old_id=0, last_new_id=0;
    always #31.25 sys_clk=~sys_clk;
    always #12.5 if (running) lane_clk=~lane_clk;
    always @(posedge sys_clk) begin
        cycle=cycle+1;
        if (!running) gap=gap+1;
        if (driver_en && !tx && cutoff<0) cutoff=cycle;
        if (!driver_en && cutoff>=0 && end_edge<0) begin
            end_edge=cycle;
            still_stopped_at_end=!running;
        end
    end
    always @(posedge lane_clk)
        if (request_valid && request_ready && connector_present) begin
            if (captures==0 && arm_valid && driver_en && fragment_ticket===arm_ticket) begin
                first_capture=cycle;
                last_old_id=request_id;
                captures=captures+1;
            end else if (captures==1 && !arm_valid && request_id===last_old_id && fragment_ticket===16'h9a08) begin
                replay_at=cycle;
            end else if (captures==1 && arm_valid && driver_en && fragment_ticket===arm_ticket) begin
                second_capture=cycle;
                last_new_id=request_id;
                captures=captures+1;
            end else $finish_and_return(3);
        end
    task wire_frame;
        input integer which;
        reg [7:0] byte_value;
        begin
            for(byte_index=0;byte_index<10;byte_index=byte_index+1) begin
                byte_value=which==1 ? diagnostic[byte_index] : following[byte_index];
                tx=0; repeat(16) @(negedge sys_clk);
                for(bit_index=0;bit_index<8;bit_index=bit_index+1) begin
                    tx=byte_value[bit_index];
                    repeat(16) @(negedge sys_clk);
                end
                tx=1; repeat(16) @(negedge sys_clk);
            end
        end
    endtask
    task offer;
        input [15:0] id, ticket;
        begin
            @(negedge lane_clk);
            request_valid=1;
            request_id=id;
            fragment_ticket=ticket;
            @(posedge lane_clk); #1 request_valid=0;
        end
    endtask
    initial begin
        if (!$value$plusargs("handoff=%d",mode)) $finish_and_return(1);
        $dumpfile("build/connector-handoff.vcd");
        $dumpvars(1,connector_handoff_tb);
        $readmemh("wire/connector-diagnostic.mem",diagnostic);
        $readmemh("wire/connector-following.mem",following);
        repeat(5) @(negedge sys_clk);
        arm_ticket=16'h9a08;
        arm_valid=1;
        fork
            begin
                driver_en=1;
                repeat(3) @(negedge sys_clk);
                wire_frame(1);
                repeat(3) @(negedge sys_clk);
                driver_en=0;
                arm_valid=0;
            end
            begin
                repeat(1578) @(negedge sys_clk);
                offer(16'h3501,16'h9a08);
                if (mode==2) begin
                    running=0;
                    repeat(48) @(negedge sys_clk);
                    running=1;
                end
            end
        join
        repeat(2) @(negedge sys_clk);
        offer(16'h3501,16'h9a08);
        repeat(15) @(negedge sys_clk);
        arm_ticket=16'h9b09;
        arm_valid=1;
        fork
            begin
                driver_en=1;
                repeat(3) @(negedge sys_clk);
                wire_frame(2);
                repeat(3) @(negedge sys_clk);
                driver_en=0;
                arm_valid=0;
            end
            begin
                repeat(100) @(negedge sys_clk);
                offer(16'h3502,16'h9b09);
            end
        join
        repeat(4) @(negedge sys_clk);
        if (captures!=2 || last_old_id!==16'h3501 || last_new_id!==16'h3502 ||
            first_capture>=end_edge || replay_at<=end_edge || second_capture<=replay_at ||
            (mode==1 && gap!=0) ||
            (mode==2 && (gap<47 || gap>49 || !still_stopped_at_end)) ||
            end_edge-cutoff!=1603 || end_edge-first_capture<3)
            $finish_and_return(4);
        $display("connector=%0d old_accept=%0d old_id=%04x first_fixture_driver_release=%0d old_retry=%0d new_accept=%0d new_id=%04x stopped_sys_cycles=%0d",
            mode,first_capture,last_old_id,end_edge,replay_at,second_capture,last_new_id,gap);
        $finish;
    end
endmodule
