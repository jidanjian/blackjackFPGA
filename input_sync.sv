`timescale 1ns/1ps


module input_sync (
    input  logic clk,
    input  logic nRST,
    input  logic tick_1khz,
    input  logic hit_btn,
    input  logic stand_btn,
    output logic hit_p,
    output logic stand_p
);

    logic hit_ff1, hit_ff2;
    logic stand_ff1, stand_ff2;

    logic hit_stable, stand_stable;

    logic [2:0] hit_count;
    logic [2:0] stand_count;

    
    always_ff @(posedge clk or negedge nRST) begin
        if (!nRST) begin
            hit_ff1 <= 0;
            hit_ff2 <= 0;
            stand_ff1 <= 0;
            stand_ff2 <= 0;
        end
        else begin
            hit_ff1 <= hit_btn;
            hit_ff2 <= hit_ff1;

            stand_ff1 <= stand_btn;
            stand_ff2 <= stand_ff1;
        end
    end

    
    always_ff @(posedge clk or negedge nRST) begin
        if (!nRST) begin
            hit_stable <= 0;
            stand_stable <= 0;

            hit_count <= 0;
            stand_count <= 0;

            hit_p <= 0;
            stand_p <= 0;
        end
        else begin
            hit_p <= 0;
            stand_p <= 0;

            if (tick_1khz) begin

                // HIT button
                if (hit_ff2 == hit_stable) begin
                    hit_count <= 0;
                end
                else if (hit_count == 4) begin
                    hit_stable <= hit_ff2;
                    hit_count <= 0;

                    if (hit_ff2)
                        hit_p <= 1;
                end
                else begin
                    hit_count <= hit_count + 1;
                end

                // STAND button
                if (stand_ff2 == stand_stable) begin
                    stand_count <= 0;
                end
                else if (stand_count == 4) begin
                    stand_stable <= stand_ff2;
                    stand_count <= 0;

                    if (stand_ff2)
                        stand_p <= 1;
                end
                else begin
                    stand_count <= stand_count + 1;
                end

            end
        end
    end

endmodule
