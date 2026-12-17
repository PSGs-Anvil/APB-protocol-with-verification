`timescale 1ns / 1ps

module APB_master(
    input clk, input reset_n, input transfer,
    input [31:0] addr, input [31:0] wdata, input write,
    input [31:0] prdata, input pready,
    output reg pselx, output reg penable,
    output reg [31:0] paddr, output reg [31:0] pwdata,
    output reg pwrite, output reg [31:0] rdata
);
    parameter idle   = 2'b00;
    parameter setup  = 2'b01;
    parameter access = 2'b10;

    reg [1:0] current_state, next_state;

    // Capture read data only on a completed read.
    always @(posedge clk or negedge reset_n) begin
        if (~reset_n)
            rdata <= 0;
        else if (pselx && penable && pready && !pwrite)
            rdata <= prdata;
    end

    always @(posedge clk or negedge reset_n) begin
        if (~reset_n)
            current_state <= idle;
        else
            current_state <= next_state;
    end

    always @(*) begin
        case (current_state)
            idle: begin
                if (transfer)
                    next_state = setup;
                else
                    next_state = idle;
            end
            setup: next_state = access;
            access: begin
                if (pready) begin
                    if (transfer)
                        next_state = setup;
                    else
                        next_state = idle;
                end else
                    next_state = access;
            end
            default: next_state = idle;
        endcase
    end

    // Register the outputs for the state being entered.
    always @(posedge clk or negedge reset_n) begin
        if (~reset_n) begin
            pselx   <= 0;
            penable <= 0;
            paddr   <= 0;
            pwdata  <= 0;
            pwrite  <= 0;
        end else begin
            case (next_state)
                idle: begin
                    pselx   <= 1'b0;
                    penable <= 1'b0;
                end
                setup: begin
                    pselx   <= 1'b1;
                    penable <= 1'b0;
                    paddr   <= addr;
                    pwdata  <= wdata;
                    pwrite  <= write;
                end
                access: begin
                    pselx   <= 1'b1;
                    penable <= 1'b1;
                end
            endcase
        end
    end
endmodule
