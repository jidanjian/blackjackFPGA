# blackjackFPGA
make blackjack work on an amd urbana


# cardSelecter
input:clock(clk)
output:weighted card value from 1-10(q), if the card is an ace(isAce)

Generate a weighted random value between 1-10 and know if the value have an ace


# dealerLogic
input:clock(clk),reset(nRST), drawnCardValue, readyToDraw, isDrawnCardAnAce
output:dealer_card_value, displayReady,finished

6 states: IDLE, STARTCARDONE, STARTCARDTWO, PULL, CHECK, FINISH

IDLE: wait for start signal

STARTCARDONE:wait for a card from the card selector and add it to the total

STARTCARDTWO:wait for a card from the card selector and add it to the total

CHECK: check the current hand value and if it is under 17 or over 21 it is going to go to finish

PULL: pull 1 card then go back to check

FINISH: send finish signal and go back to the IDLE state


displayReady is only on when the value is available to display on the screen.
dealer_card_value is the value of the entire hand
