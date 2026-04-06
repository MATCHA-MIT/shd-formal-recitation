module top (
    input  logic clk,
    input  logic rst,
    output logic q
);
    logic [1:0] state, nextstate;

    always_ff @ (posedge clk) // state register
        if (rst) state <= 2'b00;
        else state <= nextstate;

    always_comb // next state logic
        case (state)
            2'b00:   nextstate = 2'b01;
            2'b01:   nextstate = 2'b10;
            2'b10:   nextstate = 2'b00;
            default: nextstate = 2'b00;
        endcase

    always_comb // output logic
        q = (state == 2'b00); 

    always_ff @ (posedge clk) // assertion
        if (!rst)
            assert (state != 2'b11);
endmodule
