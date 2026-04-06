// A simple 2-bit arbiter granting at most one request at a time.
// req[0] has higher priority than req[1]
module top (
    input  wire       clk,
    input  wire       rst,
    input  wire [1:0] req,
    output reg  [1:0] grant
);
    wire g0 =  req[0];
    wire g1 = ~req[0] &  req[1];

    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            grant <= 2'b00;
        else
            grant <= {g1, g0};
    end

    always_ff @(posedge clk) begin
        assert(!(grant[0] && grant[1]));
    end

endmodule
