// Self-checking testbench for Vending Machine Mealy FSM

`timescale 1ns/1ps

module vending_machine_mealy_tb;

    reg  clk;
    reg  reset;
    reg  coin5;
    reg  coin10;
    wire dispense;
    wire return5;
    wire return10;

    integer errors;
    integer testcase;

    vending_machine_mealy dut (
        .clk(clk),
        .reset(reset),
        .coin5(coin5),
        .coin10(coin10),
        .dispense(dispense),
        .return5(return5),
        .return10(return10)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Task: apply one coin pulse for exactly 1 clock cycle
    task apply_coin(input reg c5, input reg c10);
        begin
            coin5  = c5;
            coin10 = c10;
            @(posedge clk);
            #1;
            coin5  = 0;
            coin10 = 0;
        end
    endtask

    // Task: check expected outputs after a coin pulse
    task check_mealy(input reg exp_disp, input reg exp_r5, input reg exp_r10);
        begin
            testcase = testcase + 1;
            if (dispense !== exp_disp || return5 !== exp_r5 || return10 !== exp_r10) begin
                $display("FAIL test %0d: dispense=%b return5=%b return10=%b | expected dispense=%b return5=%b return10=%b",
                         testcase, dispense, return5, return10, exp_disp, exp_r5, exp_r10);
                errors = errors + 1;
            end else begin
                $display("PASS test %0d: dispense=%b return5=%b return10=%b",
                         testcase, dispense, return5, return10);
            end
        end
    endtask

    initial begin
        errors   = 0;
        testcase = 0;

        reset = 1; coin5 = 0; coin10 = 0;
        repeat (2) @(posedge clk);
        #1 reset = 0;

        // Scenario 1: 5 + 5 + 5 = 15 → dispense on third coin
        $display("--- Scenario 1: 5,5,5 → expect dispense on 3rd ---");
        apply_coin(1, 0);   check_mealy(0, 0, 0); // S0→S1
        apply_coin(1, 0);   check_mealy(0, 0, 0); // S1→S2
        apply_coin(1, 0);   check_mealy(1, 0, 0); // S2→S0, dispense
        repeat (2) @(posedge clk);

        // Scenario 2: 10 + 10 = 20 → dispense + ₹5 change on second coin
        $display("--- Scenario 2: 10,10 → expect dispense + return5 on 2nd ---");
        reset = 1; repeat (2) @(posedge clk); #1 reset = 0;
        apply_coin(0, 1);   check_mealy(0, 0, 0); // S0→S2
        apply_coin(0, 1);   check_mealy(1, 1, 0); // S2→S0, dispense + ₹5
        repeat (2) @(posedge clk);

        // Scenario 3: 5 + 10 = 15 → dispense on second coin, no change
        $display("--- Scenario 3: 5,10 → expect dispense on 2nd, no change ---");
        reset = 1; repeat (2) @(posedge clk); #1 reset = 0;
        apply_coin(1, 0);   check_mealy(0, 0, 0); // S0→S1
        apply_coin(0, 1);   check_mealy(1, 0, 0); // S1→S0, dispense
        repeat (2) @(posedge clk);

        // Scenario 4: single 10 → no dispense (10 < 15)
        $display("--- Scenario 4: single 10 → expect no dispense ---");
        reset = 1; repeat (2) @(posedge clk); #1 reset = 0;
        apply_coin(0, 1);   check_mealy(0, 0, 0); // S0→S2
        repeat (2) @(posedge clk);

        $display("========================================");
        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

    // VCD dump for waveform viewing
    initial begin
        $dumpfile("outputs/vending_machine_mealy.vcd");
        $dumpvars(0, vending_machine_mealy_tb);
    end

endmodule
