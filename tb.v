`timescale 1ns / 1ps

module tb;
    reg clk, reset_n;
    reg transfer;
    reg [31:0] addr;
    reg [31:0] wdata;
    reg write;
    reg [31:0] prdata;
    reg pready;

    wire pselx;
    wire penable;
    wire [31:0] paddr;
    wire [31:0] pwdata;
    wire pwrite;
    wire [31:0] rdata;

    APB_master dut(clk, reset_n, transfer, addr,
                   wdata, write, prdata, pready,
                   pselx, penable, paddr, pwdata,
                   pwrite, rdata);

    always #5 clk = ~clk;

    initial begin
        {clk, reset_n, transfer, addr, wdata,
         write, prdata, pready} = 0;

        #20;
        reset_n = 1;

        // Write operation
        @(negedge clk);
        transfer = 1;
        addr = 32'hABCD1234;
        wdata = 32'h12345678;
        write = 1;

        @(negedge clk);
        transfer = 0;

        repeat(3) @(negedge clk);
        pready = 1;

        @(negedge clk);
        pready = 0;

        // Read operation
        @(negedge clk);
        transfer = 1;
        addr = 32'hABCD1234;
        write = 0;

        @(negedge clk);
        transfer = 0;

        repeat(3) @(negedge clk);
        prdata = 32'h12345678;
        pready = 1;

        @(negedge clk);
        pready = 0;

        #50;
        $finish;
    end
endmodule
