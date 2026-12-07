/*
`timescale 1ns / 1ps
//pull the cards base on the dealer in black jack only track total card value
module dealer_logic(
    input logic CLK,
    input logic nRST,
    input logic start,
    input logic dealerTurn,
    input logic [7:0] drawnCardValue,
    input logic readyToDraw,
    input logic isDrawnCardAnAce,
    output logic [7:0] dealer_card_value,
    output logic displayReady,
    output logic finished
);
//6 state for every step the dealer can go through
    typedef enum logic [3:0] {
        IDLE,
        STARTCARDONE,
        STARTCARDTWO,
        PULL,
        CHECK,
        FINISH
    } state_t;
    
    state_t state, next_state;
    
    // Create signal for the next values
    logic [7:0] currentValue, next_currentValue;
    logic haveAce, next_haveAce;
    logic [7:0] aceValue;

    //Added total value that inclue the ace
    assign aceValue = currentValue + (haveAce ? 8'd10 : 8'd0);

    // Next-state combinational logic
    always_comb begin : input_logic
        casez(state)
            IDLE: begin
                if (start) next_state = STARTCARDONE;
                else next_state = IDLE;
            end
            STARTCARDONE: begin
                if (readyToDraw) next_state = STARTCARDTWO;
                else next_state = STARTCARDONE;
            end
            STARTCARDTWO: begin
                if (readyToDraw) next_state = CHECK;
                else next_state = STARTCARDTWO;
            end
            CHECK: begin
                if (currentValue >= 17 || aceValue >= 17) next_state = FINISH;
                else if (dealerTurn) next_state = PULL;
                else next_state = CHECK;
            end
            PULL: begin
                if (readyToDraw) next_state = CHECK;
                else next_state = PULL;
            end
            FINISH: begin
                next_state = IDLE;
            end
            default: next_state = IDLE;
        endcase
    end

    // Sequential register updates (state and datapath)
    always_ff @(posedge CLK or negedge nRST) begin : state_register
        if (!nRST) begin
            state <= IDLE;
            currentValue <= 8'b0;
            haveAce <= 1'b0;
        end else begin
            state <= next_state;
          //I need these here so I don't assign them to 2 different places but the value is still same
            currentValue <= next_currentValue;
            haveAce <= next_haveAce;
        end
    end

    // Combinational output and datapath next-value logic
    always_comb begin : output_logic
        // Default assignments to prevent latches
        next_currentValue = currentValue;
        next_haveAce = haveAce;
        finished = 1'b0;
        displayReady = 1'b0;
        dealer_card_value = currentValue;

        casez(state)
            IDLE: begin
              //nothing
            end
            STARTCARDONE: begin
                if (readyToDraw) begin
                    next_currentValue = currentValue + drawnCardValue;
                    next_haveAce = haveAce | isDrawnCardAnAce;
                end
            end
            STARTCARDTWO: begin
                if (readyToDraw) begin
                    next_currentValue = currentValue + drawnCardValue;
                    next_haveAce = haveAce | isDrawnCardAnAce;
                end
            end
            CHECK: begin
                displayReady = 1'b1;
                if (aceValue <= 21) begin 
                    dealer_card_value = aceValue;
                end
            end
            PULL: begin
                if (readyToDraw) begin
                    next_currentValue = currentValue + drawnCardValue;
                    next_haveAce = haveAce | isDrawnCardAnAce;
                end
            end
            FINISH: begin
                displayReady = 1'b1;
                finished = 1'b1;
                if (aceValue <= 21) begin 
                    dealer_card_value = aceValue;
                end
            end
            default: ;
        endcase
    end

endmodule

*/
