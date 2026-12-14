// Vending Machine Mealy FSM (Verilog)
// Accepts ₹5 and ₹10 coins; item costs ₹15.
// Mealy outputs depend on current state AND present input.

module vending_machine_mealy (
    input  wire clk,
    input  wire reset,
    input  wire coin5,   // ₹5 coin inserted (1-clk pulse)
    input  wire coin10,  // ₹10 coin inserted (1-clk pulse)
    output wire dispense,   // dispense item (Mealy output)
    output wire return5,    // return ₹5 change (Mealy output)
    output wire return10    // return ₹10 change (Mealy output)
);

    // State encoding
    localparam S0 = 2'b00; // ₹0 accumulated
    localparam S1 = 2'b01; // ₹5 accumulated
    localparam S2 = 2'b10; // ₹10 accumulated

    reg [1:0] state, next_state;
    reg       dispense_reg, return5_reg, return10_reg;

    // Combinational next-state and output logic (Mealy)
    always @(*) begin
        next_state   = state;
        dispense_reg   = 1'b0;
        return5_reg    = 1'b0;
        return10_reg   = 1'b0;

        case (state)
            S0: begin
                if (coin5) begin
                    next_state = S1;
                end else if (coin10) begin
                    next_state = S2;
                end
            end

            S1: begin
                if (coin5) begin
                    next_state = S2;          // 5 + 5 = 10
                end else if (coin10) begin
                    next_state = S0;          // 5 + 10 = 15 → dispense
                    dispense_reg = 1'b1;
                end
            end

            S2: begin
                if (coin5) begin
                    next_state = S0;          // 10 + 5 = 15 → dispense
                    dispense_reg = 1'b1;
                end else if (coin10) begin
                    next_state = S0;          // 10 + 10 = 20 → dispense + ₹5 change
                    dispense_reg = 1'b1;
                    return5_reg  = 1'b1;
                end
            end
        endcase
    end

    // Sequential state register
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= S0;
        else
            state <= next_state;
    end

    assign dispense   = dispense_reg;
    assign return5    = return5_reg;
    assign return10   = return10_reg;

endmodule
