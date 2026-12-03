
`timescale 1ns/1ps

module testbench;

    logic clk = 0;
    logic rst = 1;

    logic hit_btn = 0;
    logic stand_btn = 0;

    logic tick_1khz;
    logic hit_p;
    logic stand_p;

    integer cycles = 0;
    integer tick_total = 0;
    integer hit_total = 0;
    integer stand_total = 0;

    logic prev_hit = 0;
    logic prev_stand = 0;

    
    always #5 clk = ~clk;

    
    tick_gen uut_tick (
        .clk(clk),
        .rst(rst),
        .tick_1khz(tick_1khz)
    );

    
    input_sync uut_input (
        .clk(clk),
        .rst(rst),
        .tick_1khz(tick_1khz),
        .hit_btn(hit_btn),
        .stand_btn(stand_btn),
        .hit_p(hit_p),
        .stand_p(stand_p)
    );

    
    always @(posedge clk) begin
        #1;

        if (!rst) begin
            cycles = cycles + 1;

            if (tick_1khz) begin
                if (cycles != 100000)
                    $fatal(1, "Incorrect tick timing");

                cycles = 0;
                tick_total = tick_total + 1;

                $display("PASS: 1 kHz tick at %0t", $time);
            end

            if (hit_p) begin
                hit_total = hit_total + 1;
                $display("HIT pulse at %0t", $time);
            end

            if (stand_p) begin
                stand_total = stand_total + 1;
                $display("STAND pulse at %0t", $time);
            end

            if (hit_p && prev_hit)
                $fatal(1, "HIT pulse too long");

            if (stand_p && prev_stand)
                $fatal(1, "STAND pulse too long");

            prev_hit = hit_p;
            prev_stand = stand_p;
        end
    end

    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, rst, hit_btn, stand_btn,
                  tick_1khz, hit_p, stand_p);

        // Reset
        #100;
        rst = 0;

       
        #100000;
        hit_btn = 1;

        #100000;
        hit_btn = 0;

        #100000;
        hit_btn = 1;

        #100000;
        hit_btn = 0;

        #100000;
        hit_btn = 1;

        
        #10000000;

        if (hit_total != 1)
            $fatal(1, "HIT debounce failed");

        $display("PASS: HIT generated exactly one pulse");

        
        hit_btn = 0;
        #6000000;

        
        stand_btn = 1;

        #100000;
        stand_btn = 0;

        #100000;
        stand_btn = 1;

        
        #10000000;

        if (stand_total != 1)
            $fatal(1, "STAND debounce failed");

        $display("PASS: STAND generated exactly one pulse");

        
        stand_btn = 0;
        #6000000;

       
        hit_btn = 1;
        #6000000;

        if (hit_total != 2)
            $fatal(1, "Second HIT press failed");

        if (tick_total < 2)
            $fatal(1, "Not enough ticks generated");

        $display("---------------------------");
        $display("ALL TESTS PASSED");
        $display("Total HIT pulses: %0d", hit_total);
        $display("Total STAND pulses: %0d", stand_total);
        $display("---------------------------");

        $finish;
    end

endmodule