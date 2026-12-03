`timescale 1ns/1ps


module tick_gen (
    input  logic clk,
    input  logic rst,
    output logic tick_1khz
);

    logic [16:0] count;

    always_ff @(posedge clk) begin
        if (rst) begin
            count <= 0;
            tick_1khz <= 0;
        end
        else if (count == 99999) begin
            count <= 0;
            tick_1khz <= 1;
        end
        else begin
            count <= count + 1;
            tick_1khz <= 0;
        end
    end

endmodule

