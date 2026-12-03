`timescale 1ns / 1ps
// game_control: runs the overall blackjack game
// deal 4 cards (player, dealer, player, dealer) -> player hits/stands
// -> dealer plays (dealer_logic) -> decide win / lose / draw
// It also keeps the player's hand total, since no other module does that yet.
//
// Assumes hit, stand and start are already debounced one-cycle pulses.
module game_control(
    input  logic       CLK,
    input  logic       nRST,
    input  logic       start,            // start a new hand
    input  logic       hit,
    input  logic       stand,
    input  logic [7:0] cardValue,        // from card_lfsr (q)
    input  logic       isCardAce,        // from card_lfsr (isAce)
    input  logic       dealerFinished,   // from dealer_logic (finished)
    input  logic [7:0] dealerValue,      // from dealer_logic (dealer_card_value)
    output logic       dealerStart,      // to dealer_logic (start)
    output logic       dealerDraw,       // to dealer_logic (readyToDraw)
    output logic       dealerTurn,       // to dealer_logic (dealerTurn)
    output logic [7:0] player_total,     // player's best total, for the display
    output logic       win,
    output logic       lose,
    output logic       draw
);
    // 10 states for every step of the game
    typedef enum logic [3:0] {
        IDLE,
        DEAL_P1,   // player card 1 (also tells the dealer to start)
        DEAL_D1,   // dealer card 1
        DEAL_P2,   // player card 2
        DEAL_D2,   // dealer card 2
        PLAYER,    // wait for hit or stand
        HIT,       // give the player one card
        CHECK,     // did the player bust?
        DEALER,    // let dealer_logic play until it finishes
        RESULT     // show win / lose / draw
    } state_t;

    state_t state, next_state;

    // player hand: total counting aces as 1, and whether there is an ace
    logic [7:0] playerValue;
    logic       playerAce;
    logic [7:0] playerAceValue;

    // remember the dealer's final total, because finished is only a 1-cycle pulse
    logic       dealerDone;
    logic [7:0] dealerTotal;

    // an ace counts as 11 if that does not bust the hand
    assign playerAceValue = playerValue + 8'd10;
    assign player_total   = (playerAce && playerAceValue <= 21) ? playerAceValue : playerValue;

    // ---------------- state register ----------------
    always_ff @(posedge CLK or negedge nRST) begin
        if (!nRST) state <= IDLE;
        else       state <= next_state;
    end

    // ---------------- player hand ----------------
    always_ff @(posedge CLK or negedge nRST) begin
        if (!nRST) begin
            playerValue <= 8'd0;
            playerAce   <= 1'b0;
        end else if (state == DEAL_P1) begin          // first card: replace the old hand
            playerValue <= cardValue;
            playerAce   <= isCardAce;
        end else if (state == DEAL_P2 || state == HIT) begin   // later cards: add
            playerValue <= playerValue + cardValue;
            playerAce   <= playerAce | isCardAce;
        end
    end

    // ---------------- catch the dealer's result ----------------
    always_ff @(posedge CLK or negedge nRST) begin
        if (!nRST) begin
            dealerDone  <= 1'b0;
            dealerTotal <= 8'd0;
        end else if (state == DEAL_P1) begin          // new hand: forget the old result
            dealerDone  <= 1'b0;
        end else if (dealerFinished) begin            // the dealer can finish at any time
            dealerDone  <= 1'b1;
            dealerTotal <= dealerValue;
        end
    end

    // ---------------- next state ----------------
    always_comb begin
        next_state = state;
        case (state)
            IDLE:    if (start) next_state = DEAL_P1;
            DEAL_P1: next_state = DEAL_D1;
            DEAL_D1: next_state = DEAL_P2;
            DEAL_P2: next_state = DEAL_D2;
            DEAL_D2: next_state = PLAYER;
            PLAYER: begin
                if (hit)        next_state = HIT;
                else if (stand) next_state = DEALER;
            end
            HIT:     next_state = CHECK;
            CHECK: begin
                // even on a bust, the dealer still finishes its hand so that
                // dealer_logic gets back to IDLE for the next game
                if (playerValue > 21) next_state = DEALER;
                else                  next_state = PLAYER;
            end
            DEALER:  if (dealerDone) next_state = RESULT;
            RESULT:  if (start) next_state = DEAL_P1;
            default: next_state = IDLE;
        endcase
    end

    // ---------------- outputs ----------------
    always_comb begin
        // defaults so there are no latches
        dealerStart = 1'b0;
        dealerDraw  = 1'b0;
        dealerTurn  = 1'b0;
        win  = 1'b0;
        lose = 1'b0;
        draw = 1'b0;

        case (state)
            DEAL_P1: dealerStart = 1'b1;
            DEAL_D1: dealerDraw  = 1'b1;
            DEAL_D2: dealerDraw  = 1'b1;
            DEALER: begin
                dealerTurn = 1'b1;
                dealerDraw = 1'b1;
            end
            RESULT: begin
                if (playerValue > 21)               lose = 1'b1;  // player bust
                else if (dealerTotal > 21)          win  = 1'b1;  // dealer bust
                else if (player_total == dealerTotal) draw = 1'b1;
                else if (player_total > dealerTotal)  win  = 1'b1;
                else                                lose = 1'b1;
            end
            default: ;
        endcase
    end

endmodule
