`timescale 1ns/1ps
module serial_receive_probe;
    reg wire_rx=1;
    reg clk=0, turn=0;
    reg [7:0] bytes [0:9];
    integer bit_div, length, mode, position, band, seen=0;
    reg [15:0] check=0;
    reg [7:0] epoch_key;
    always #5 clk=~clk;
    function [15:0] crc_byte;
        input [15:0] last;
        input [7:0] value;
        reg [15:0] result;
        integer bit_no;
        begin
            result=last ^ {8'b0,value};
            for(bit_no=0;bit_no<8;bit_no=bit_no+1)
                result=(result>>1) ^ (result[0]?16'h8408:16'h0);
            crc_byte=result;
        end
    endfunction
    initial begin
        if(!$value$plusargs("wire_case=%d",mode)) $finish_and_return(1);
        $dumpfile("build/serial-in.vcd");
        $dumpvars(1,serial_receive_probe);
        if(mode==1) begin
            $readmemh("wire/legacy-rate.mem",bytes,0,7);
            length=8;
            bit_div=32;
            epoch_key=bytes[2];
        end else begin
            if(mode==2) $readmemh("wire/fast-old-ack.mem",bytes);
            else $readmemh("wire/fast-new-get.mem",bytes);
            length=10;
            bit_div=16;
            epoch_key=bytes[1];
        end
        check=16'hffff;
        for(position=0;position<length;position=position+1) begin
            @(negedge clk);
            if(position<length-2) check=crc_byte(check,bytes[position]);
            wire_rx=0;
            repeat(bit_div) @(negedge clk);
            for(band=0;band<8;band=band+1) begin
                wire_rx=bytes[position][band];
                repeat(bit_div) @(negedge clk);
            end
            wire_rx=1;
            repeat(bit_div-1) @(negedge clk);
            seen=seen+1;
        end
        if(~check!=={bytes[length-1],bytes[length-2]}) $finish_and_return(2);
        if((mode==3 && epoch_key!=8'h9b) || (mode!=3 && epoch_key!=8'h9a))
            $finish_and_return(3);
        $display("wire mode=%0d frame_bytes=%0d crc=%04x opcode=%02x source_epoch=%02x",
                 mode,seen,~check,bytes[0],epoch_key);
        $finish;
    end
endmodule
