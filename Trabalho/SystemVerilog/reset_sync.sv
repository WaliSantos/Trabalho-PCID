module reset_sync (
    input  logic clk,
    input  logic async_rst, // Entrada RESET externa (ativo em nível alto)
    output logic sync_rst   // Reset interno sincronizado com 'clk'
);
    logic rst_meta;

    always_ff @(posedge clk or posedge async_rst) begin
        if (async_rst) begin
            rst_meta <= 1'b1;
            sync_rst <= 1'b1;
        end else begin
            rst_meta <= 1'b0;
            sync_rst <= rst_meta;
        end
    end
endmodule