`timescale 1ns / 1ps

module dealer_logic(
    input  logic CLK,
    input  logic nRST,
    input  logic dealerTurn,
    input  logic [4:0] initialHandValue,
    input  logic initialHandHasAce,
    input  logic [7:0] drawnCardValue,
    input  logic readyToDraw,
    input  logic isDrawnCardAnAce,
    output logic [4:0] dealer_card_value,
    output logic displayReady,
    output logic finished
);
    typedef enum logic [1:0] {
        IDLE,
        CHECK,
        DRAW,
        DONE
    } state_t;

    state_t state, next_state;

    logic [4:0] total, next_total;
    logic haveAce, next_haveAce;

    // Take exactly one card per press, even if readyToDraw is held high
    logic drawPrev, drawPulse;
    assign drawPulse = readyToDraw & ~drawPrev;

    // Hand value: count one ace as 11 if that doesn't bust.
    logic [5:0] softTotal;
    logic softValid;
    logic [4:0] handValue;

    assign softTotal = {1'b0, total} + 6'd10;
    assign softValid = haveAce && (softTotal <= 6'd21);
    assign handValue = softValid ? softTotal[4:0] : total;

    // Next-state logic
    always_comb begin
        next_state = state;
        case (state)
            IDLE: if (dealerTurn) next_state = CHECK;
            CHECK: begin
                if (handValue >= 5'd17) next_state = DONE; // stand (or bust)
                else next_state = DRAW;  // hit
            end
            DRAW: if (drawPulse) next_state = CHECK;
            DONE: if (!dealerTurn) next_state = IDLE; // wait for next round
            default: next_state = IDLE;
        endcase
    end

    
    always_ff @(posedge CLK or negedge nRST) begin
        if (!nRST) begin
            state <= IDLE;
            total <= '0;
            haveAce <= 1'b0;
            drawPrev <= 1'b0;
        end else begin
            state <= next_state;
            total <= next_total;
            haveAce <= next_haveAce;
            drawPrev <= readyToDraw;
        end
    end

    
    always_comb begin
        next_total = total;
        next_haveAce = haveAce;

        if (state == IDLE && dealerTurn) begin
            next_total = initialHandValue;
            next_haveAce = initialHandHasAce;
        end else if (state == DRAW && drawPulse) begin
            next_total = total + drawnCardValue[4:0];
            next_haveAce = haveAce | isDrawnCardAnAce;
        end
    end

    // Outputs
    assign dealer_card_value = handValue;
    assign displayReady = (state != IDLE);
    assign finished = (state == DONE);

endmodule
