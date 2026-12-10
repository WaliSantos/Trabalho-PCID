module sync_2ff (
    input  logic clk,
    input  logic rst,
    input  logic d_in,
    output logic d_out
);
    logic meta;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            meta  <= 1'b0;
            d_out <= 1'b0;
        end else begin
            meta  <= d_in;
            d_out <= meta;
        end
    end
endmodule