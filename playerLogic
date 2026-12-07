`timescale 1ns / 1ps

module player_hand(
    input logic CLK,
    input logic nRST,
    input logic start,
    input logic [4:0] initialHandValue,
    input logic initialHandHasAce,
    input logic hit_p,
    input logic stand_p,
    input logic [7:0] drawnCardValue,
    input logic isDrawnCardAnAce,
    output logic [4:0] player_card_value,
    output logic playerTurn,
    output logic playerDone,
    output logic bust
);
    typedef enum logic [1:0] {
        IDLE,
        PLAY,
        DONE
    } state_t;

    state_t state, next_state;

    logic [4:0] total, next_total;
    logic haveAce, next_haveAce;

    // Hand value: count one ace as 11 if it doesnt bust
    logic [5:0] softTotal;
    logic softValid;
    logic [4:0] handValue;
    logic isBust;

    assign softTotal = {1'b0, total} + 6'd10;
    assign softValid = haveAce && (softTotal <= 6'd21);
    assign handValue = softValid ? softTotal[4:0] : total;
    assign isBust = (total > 5'd21); // hard total over 21 = bust

    // Next-state logic
    always_comb begin
        next_state = state;
        case (state)
            IDLE: if (start) next_state = PLAY;
            PLAY: begin
                if (isBust || handValue == 5'd21) next_state = DONE; // turn ends automatically
                else if (stand_p) next_state = DONE;
            end
            DONE: if (start) next_state = PLAY; // next round
            default: next_state = IDLE;
        endcase
    end

    always_ff @(posedge CLK or negedge nRST) begin
        if (!nRST) begin
            state <= IDLE;
            total <= '0;
            haveAce <= 1'b0;
        end else begin
            state <= next_state;
            total <= next_total;
            haveAce <= next_haveAce;
        end
    end

    always_comb begin
        next_total = total;
        next_haveAce = haveAce;

        if ((state == IDLE || state == DONE) && start) begin
            next_total = initialHandValue;
            next_haveAce = initialHandHasAce;
        end else if (state == PLAY && hit_p && !stand_p && !isBust && handValue != 5'd21) begin
            next_total = total + drawnCardValue[4:0];
            next_haveAce = haveAce | isDrawnCardAnAce;
        end
    end

    // Outputs
    assign player_card_value = handValue;
    assign playerTurn = (state == PLAY);
    assign playerDone = (state == DONE);
    assign bust = isBust;

endmodule
