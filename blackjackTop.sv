`timescale 1ns / 1ps
module blackjack_top(
    input logic CLK,
    input logic btn_reset,
    input logic btn_start,
    input logic btn_hit,
    input logic btn_stand,
    output logic [6:0] D0_SEG,
    output logic [3:0] D0_AN,
    output logic [6:0] D1_SEG,
    output logic [3:0] D1_AN,
    output logic [3:0] led // [0] win, [1] lose, [2] push, [3] player's turn
);
    // Reset: every module uses active-low async nRST
    logic nRST;
    assign nRST = ~btn_reset;

    logic tick_1khz;
    logic [7:0] card;
    logic cardIsAce;

    logic start_p, hit_p, stand_p;

    logic [4:0] playerStartValue, dealerStartValue;
    logic playerStartAce, dealerStartAce;
    logic [4:0] dealerUpCard, dealerShown, playerShown;
    logic dealDone, dealStart;

    logic [4:0] playerTotal, dealerTotal;
    logic playerTurn, playerDone, playerBust;
    logic dealerDisplay, dealerDone;

    logic dealerTick;
    logic [8:0] dealerCount;

    // Timing
    // --------------------------------
  
    tick_gen tick1k (
        .clk(CLK),
        .nRST(nRST),
        .tick_1khz(tick_1khz)
    );

  // Slow tick that is one pulse every 500 ms (used for initial deal and dealer draws)
    always_ff @(posedge CLK or negedge nRST) begin
        if (!nRST) begin
            dealerCount <= '0;
            dealerTick <= 1'b0;
        end else begin
            dealerTick <= 1'b0;
            if (tick_1khz) begin
                if (dealerCount == 9'd499) begin
                    dealerCount <= '0;
                    dealerTick <= 1'b1;
                end else begin
                    dealerCount <= dealerCount + 1;
                end
            end
        end
    end

    // Buttons
    // --------------------------------
  
    input_sync playerButtons (
        .clk(CLK), .nRST(nRST), .tick_1khz(tick_1khz),
        .hit_btn(btn_hit), .stand_btn(btn_stand),
        .hit_p(hit_p), .stand_p(stand_p)
    );

    // Reuse input_sync for start button
    input_sync startButton (
        .clk(CLK), .nRST(nRST), .tick_1khz(tick_1khz),
        .hit_btn(btn_start), .stand_btn(1'b0),
        .hit_p(start_p), .stand_p()
    );

    // Only allow a new round when player and dealer are done, or player bust.
    assign dealStart = start_p & ~playerTurn & ~(playerDone & ~playerBust & ~dealerDone);

  
    // Making random cards
    // --------------------------------
  
    card_lfsr deck (
        .clk(CLK),
        .q(card),
        .isAce(cardIsAce)
    );

    // Initial deal
    // --------------------------------
    initial_deal deal (
        .CLK, .nRST,
        .start_p(dealStart),
        .dealTick(dealerTick),
        .drawnCardValue(card),
        .isDrawnCardAnAce(cardIsAce),
        .playerStartValue(playerStartValue),
        .playerStartAce(playerStartAce),
        .dealerStartValue(dealerStartValue),
        .dealerStartAce(dealerStartAce),
        .dealerUpCard(dealerUpCard),
        .dealDone(dealDone)
    );

    // Player turn
    // --------------------------------
    player_hand player (
        .CLK, .nRST,
        .start(dealDone),
        .initialHandValue(playerStartValue),
        .initialHandHasAce(playerStartAce),
        .hit_p(hit_p),
        .stand_p(stand_p),
        .drawnCardValue(card),
        .isDrawnCardAnAce(cardIsAce),
        .player_card_value(playerTotal),
        .playerTurn(playerTurn),
        .playerDone(playerDone),
        .bust(playerBust)
    );

    // Dealer turn
    // --------------------------------
    dealer_logic dealer (
        .CLK, .nRST,
        .dealerTurn(playerDone & ~playerBust), // skip the dealer if the player busts
        .initialHandValue(dealerStartValue),
        .initialHandHasAce(dealerStartAce),
        .drawnCardValue(card),
        .readyToDraw(dealerTick),
        .isDrawnCardAnAce(cardIsAce),
        .dealer_card_value(dealerTotal),
        .displayReady(dealerDisplay),
        .finished(dealerDone)
    );

    // Result of game
    // --------------------------------
    logic playerWin, playerLose, push;

    always_comb begin
        playerWin = 1'b0;
        playerLose = 1'b0;
        push = 1'b0;

        if (playerDone) begin
            if (playerBust) begin
                playerLose = 1'b1;
            end else if (dealerDone) begin
                if (dealerTotal > 5'd21) playerWin = 1'b1; // dealer bust
                else if (playerTotal > dealerTotal) playerWin = 1'b1;
                else if (playerTotal == dealerTotal) push = 1'b1;
                else playerLose = 1'b1;
            end
        end
    end

    assign led = {playerTurn, push, playerLose, playerWin};

    // Output displays
    // --------------------------------
  
    // Player display: running total during the initial deal, then the live hand
    always_comb begin
        if (playerTurn || playerDone)
            playerShown = playerTotal;
        else
            playerShown = playerStartValue;
    end

    seven_segment playerDisp (
        .clk(CLK),
        .num(playerShown),
        .seg(D0_SEG),
        .an(D0_AN)
    );

    // Dealer display: one card from initial deal, then rutting total
    always_comb begin
        if (dealerDisplay)
            dealerShown = dealerTotal;
        else
            dealerShown = (dealerUpCard == 5'd1) ? 5'd11 : dealerUpCard;
    end

    seven_segment dealerDisp (
        .clk(CLK),
        .num(dealerShown),
        .seg(D1_SEG),
        .an(D1_AN)
    );

endmodule
