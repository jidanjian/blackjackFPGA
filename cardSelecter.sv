`timescale 1ns / 1ps

//generate a weighted random number from 1-10
//output the value of the card and if the card is an ACE
module card_lfsr (
    input  logic       clk,
    input  logic       rst,
    output logic [7:0] q,       // the value of the card
    output logic       isAce    // 1 if the card is an Ace
);

    // 16 bits LSFR for random bumber generation
    logic [15:0] state = 16'h0001;//when power up use the start seed
    logic        feedback;
    logic [3:0]  rank;//the random card's value


    //the initial value is only reseted during a power up
    always_ff @(posedge clk) begin
        //create a peusdo random number in the LSFT
        assign feedback = state[15] ^ state[14] ^ state[12] ^ state[3];
        state <= {state[14:0], feedback};
    end

   //get the value of the face of the card
    //13 different card can be drawn
    assign rank = state % 13;

    //turn the card into value
    always_comb begin
        if (rank == 0) begin//ACE
            q     = 8'd1;
            isAce = 1'b1;
        end else if (rank <= 8) begin//card 2-9
            q     = rank + 8'd1;
            isAce = 1'b0;
        end else begin//10 and J,Q,K are all 10
            q     = 8'd10;
            isAce = 1'b0;
        end
    end
endmodule
