module seven_segment (
  input logic clk,
  input logic [4:0] num,
  output logic [6:0] seg,
  output logic [3:0] an
);
  
  logic [3:0] tens, ones;
  assign tens = num / 10;
  assign ones = num % 10;
  
  // Need a clock divider because you can only control one digit of a group of four seven segments at a time, so you have to switch between the digit you control. The time to switch can't be the clock cycle as that is way too fast and would cause issues. 
  logic [17:0] count = '0;
    always_ff @(posedge clk)
        count <= count + 1;
  
  logic [3:0] digit;
  
  always_comb begin
    if (count[17] == 1'b0) begin
      an = 4'b1110;
      digit = ones;
    end else begin
      an = 4'b1101;
      digit = tens;
    end
  end
  
  always_comb begin
    case(digit)
      4'd0: seg = 8'b11000000;
      4'd1: seg = 8'b11111001;
      4'd2: seg = 8'b10100100;
      4'd3: seg = 8'b10110000;
      4'd4: seg = 8'b10011001;
      4'd5: seg = 8'b10010010;
      4'd6: seg = 8'b10000010;
      4'd7: seg = 8'b11111000;
      4'd8: seg = 8'b10000000;
      4'd9: seg = 8'b10010000;
      default: seg = 8'b11111111;
    endcase
  end
endmodule
    
  
  
