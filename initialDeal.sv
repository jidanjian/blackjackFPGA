`timescale 1ns / 1ps
module initial_deal(
    input logic CLK,
    input logic nRST,
    input logic start_p,
    input logic dealTick,
    input logic [7:0] drawnCardValue,
    input logic isDrawnCardAnAce,
    output logic [4:0] playerStartValue,
    output logic playerStartAce,
    output logic [4:0] dealerStartValue,
    output logic dealerStartAce,
    output logic [4:0] dealerUpCard,
    output logic dealDone
);
    typedef enum logic [2:0] {
        IDLE,
        PLAYER1,
        DEALER1,
        PLAYER2,
        DEALER2,
        DONE
    } state_t;

    state_t state, next_state;

    logic [4:0] pValue, next_pValue;
    logic [4:0] dValue, next_dValue;
    logic pAce, next_pAce;
    logic dAce, next_dAce;
    logic [4:0] dUp, next_dUp; // dealer's up card

    // Next-state logic
    always_comb begin
        next_state = state;
        case (state)
            IDLE: if (start_p) next_state = PLAYER1;
            PLAYER1: if (dealTick) next_state = DEALER1;
            DEALER1: if (dealTick) next_state = PLAYER2;
            PLAYER2: if (dealTick) next_state = DEALER2;
            DEALER2: if (dealTick) next_state = DONE;
            DONE: next_state = IDLE;
            default: next_state = IDLE;
        endcase
    end
  
    always_ff @(posedge CLK or negedge nRST) begin
        if (!nRST) begin
            state <= IDLE;
            pValue <= '0;
            dValue <= '0;
            pAce <= 1'b0;
            dAce <= 1'b0;
            dUp <= '0;
        end else begin
            state <= next_state;
            pValue <= next_pValue;
            dValue <= next_dValue;
            pAce <= next_pAce;
            dAce <= next_dAce;
            dUp <= next_dUp;
        end
    end

    always_comb begin
        next_pValue = pValue;
        next_dValue = dValue;
        next_pAce = pAce;
        next_dAce = dAce;
        next_dUp = dUp;

        case (state)
            IDLE: begin
                if (start_p) begin
                    next_pValue = '0;
                    next_dValue = '0;
                    next_pAce = 1'b0;
                    next_dAce = 1'b0;
                    next_dUp = '0;
                end
            end
            PLAYER1, PLAYER2: begin
                if (dealTick) begin
                    next_pValue = pValue + drawnCardValue[4:0];
                    next_pAce = pAce | isDrawnCardAnAce;
                end
            end
            DEALER1, DEALER2: begin
                if (dealTick) begin
                    next_dValue = dValue + drawnCardValue[4:0];
                    next_dAce = dAce | isDrawnCardAnAce;
                    // The first dealer card is the face-up card
                    if (state == DEALER1) next_dUp = drawnCardValue[4:0];
                end
            end
            default: ;
        endcase
    end

    // Outputs
    assign playerStartValue = pValue;
    assign playerStartAce = pAce;
    assign dealerStartValue = dValue;
    assign dealerStartAce = dAce;
    assign dealerUpCard = dUp;
    assign dealDone = (state == DONE);

endmodule
