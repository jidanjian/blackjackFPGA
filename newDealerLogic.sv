`timescale 1ns / 1ps
// Dealer logic for blackjack: tracks the dealer's total card value only.
// The top module does the initial deal (triggered by start) and passes in
// the dealer's starting hand. When dealerTurn goes high, this module loads
// that hand and hits until it reaches 17 or more (stands on soft 17).
// Cards come from the free-running card_lfsr; one card is taken on each
// rising edge of readyToDraw.
module dealer_logic(
    input  logic       CLK,
    input  logic       nRST,
    input  logic       dealerTurn,        // player is done, dealer plays
    input  logic [4:0] initialHandValue,  // sum of dealer's 2 starting cards (ace = 1)
    input  logic       initialHandHasAce, // 1 if either starting card is an ace
    input  logic [7:0] drawnCardValue,    // card_lfsr.q (1-10)
    input  logic       readyToDraw,       // draw request (synchronized/debounced)
    input  logic       isDrawnCardAnAce,  // card_lfsr.isAce
    output logic [4:0] dealer_card_value, // 0-26, goes straight to seven_segment.num
    output logic       displayReady,      // high while the dealer is playing or done
    output logic       finished           // high once the dealer stands/busts
);
    typedef enum logic [1:0] {
        IDLE,
        CHECK,
        DRAW,
        DONE
    } state_t;

    state_t state, next_state;

    // Datapath registers
    // Hard total max is 26 (hit on 16 + a 10), so 5 bits is enough
    logic [4:0] total,   next_total;
    logic       haveAce, next_haveAce;

    // Take exactly one card per press, even if readyToDraw is held high
    logic drawPrev, drawPulse;
    assign drawPulse = readyToDraw & ~drawPrev;

    // Hand value: count one ace as 11 if that doesn't bust.
    // softTotal needs 6 bits (26 + 10 = 36 would overflow 5 bits)
    logic [5:0] softTotal;
    logic       softValid;
    logic [4:0] handValue;

    assign softTotal = {1'b0, total} + 6'd10;
    assign softValid = haveAce && (softTotal <= 6'd21);
    assign handValue = softValid ? softTotal[4:0] : total;

    // Next-state logic
    always_comb begin : next_state_logic
        next_state = state;
        case (state)
            IDLE:  if (dealerTurn) next_state = CHECK;
            CHECK: begin
                if (handValue >= 5'd17) next_state = DONE;  // stand (or bust)
                else                    next_state = DRAW;  // hit
            end
            DRAW:  if (drawPulse)   next_state = CHECK;
            DONE:  if (!dealerTurn) next_state = IDLE;      // wait for next round
            default:                next_state = IDLE;
        endcase
    end

    // Registers
    always_ff @(posedge CLK or negedge nRST) begin : registers
        if (!nRST) begin
            state    <= IDLE;
            total    <= '0;
            haveAce  <= 1'b0;
            drawPrev <= 1'b0;
        end else begin
            state    <= next_state;
            total    <= next_total;
            haveAce  <= next_haveAce;
            drawPrev <= readyToDraw;
        end
    end

    // Datapath next values
    always_comb begin : datapath
        next_total   = total;
        next_haveAce = haveAce;

        if (state == IDLE && dealerTurn) begin
            // Load the starting hand from the top module (clears last game)
            next_total   = initialHandValue;
            next_haveAce = initialHandHasAce;
        end else if (state == DRAW && drawPulse) begin
            next_total   = total + drawnCardValue[4:0];
            next_haveAce = haveAce | isDrawnCardAnAce;
        end
    end

    // Outputs
    assign dealer_card_value = handValue;
    assign displayReady      = (state != IDLE);
    assign finished          = (state == DONE);

endmodule
