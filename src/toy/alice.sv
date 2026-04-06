// Alice is a fast thinker who immediately submits answer 
module Alice(
    input  logic clock,
    input  logic reset,

    input  logic        question_valid,
    input  logic [31:0] question,
    output logic        submitted,
    output logic [31:0] answer
);

    always_ff @(posedge clock) begin
        if (reset) begin
            submitted <= 1'b0;
            answer <= 32'b0;
        end else begin
            if (question_valid) begin
                submitted <= 1'b1;
                answer <= question + 32'b1;
            end
        end
    end

endmodule
