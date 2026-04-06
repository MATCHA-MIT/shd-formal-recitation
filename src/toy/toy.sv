module top(
    input logic        clock,
    input logic        reset,
    input logic [31:0] question
);

    logic resetted = 1'b0;
    logic question_valid;

    logic        a_submitted;
    logic [31:0] a_answer;
    logic        b_submitted;
    logic [31:0] b_answer;

    Alice a(
        .clock(clock),
        .reset(reset),
        .question_valid(question_valid),
        .question(question),
        .submitted(a_submitted),
        .answer(a_answer)
    );

    Bob b(
        .clock(clock),
        .reset(reset),
        .question_valid(question_valid),
        .question(question),
        .submitted(b_submitted),
        .answer(b_answer)
    );

    always_ff @(posedge clock) begin
        if (reset) begin
            resetted <= 1'b1;
            question_valid <= 1'b1;
        end else begin
            // Ask the question and wait for both to answer
            if (question_valid) begin
                question_valid <= 1'b0;
            end else if (a_submitted && b_submitted) begin
                question_valid <= 1'b1;
            end
        end
    end

    always_comb assume (resetted ^ reset);

    always_comb assert (!resetted || !a_submitted || !b_submitted || a_answer == b_answer);

endmodule
