`timescale 1ns/1ps
module durable_port_probe;
    reg clk=0;
    reg sent_valid=0, sent_done=0, queue_reset=0, uart_reset=0;
    reg status_valid=0;
    reg [7:0] line_generation=8'h9a, observed_generation=8'h9a;
    reg [15:0] record_number=16'hfff8, observed_record=16'hfff8;
    reg [15:0] completion_crc=16'h5b29, observed_crc=16'h5b29;
    reg query_authorization=0, confirmation_valid=0;
    integer mode, beat, physical_stop=1600, observed_stop=-1, completion_at=-1, reboot_at=-1;
    integer status_observed=-1;
    always #5 clk=~clk;
    always @(posedge clk) begin
        if(sent_valid) observed_stop=beat-1;
        if(sent_done) completion_at=beat-1;
        if(uart_reset) reboot_at=beat-1;
        if(status_valid) status_observed=beat-1;
        if(confirmation_valid && {observed_generation,observed_record,observed_crc}
                !=={8'h9a,16'hfff8,16'h5b29})
            $finish_and_return(2);
    end
    initial begin
        if(!$value$plusargs("durable_case=%d",mode)) $finish_and_return(1);
        $dumpfile("build/durable.vcd");
        $dumpvars(1,durable_port_probe);
        for(beat=0;beat<1740;beat=beat+1) begin
            @(negedge clk);
            sent_valid=beat==1600;
            sent_done=beat==1643 && mode==1;
            uart_reset=beat==1644;
            queue_reset=0;
            line_generation=beat<1644?8'h9a:8'h9b;
            status_valid=beat==1652;
            query_authorization=mode==1 && status_valid;
            confirmation_valid=beat==1663;
        end
        if(observed_stop!=1600 || reboot_at!=1644 || status_observed!=1652
           || (mode==1 && completion_at!=1643) || (mode==2 && completion_at!=-1))
            $finish_and_return(3);
        $display("durable mode=%0d last_stop=%0d external_completed=%0d reset=%0d status_poll=%0d old_epoch=%02x new_epoch=%02x",
                 mode,observed_stop,completion_at,reboot_at,status_observed,observed_generation,line_generation);
        $finish;
    end
endmodule
