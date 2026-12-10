module async_comm_top #(
    parameter int DATA_WIDTH = 16,
    parameter int NUM_WORDS  = 16
) (
    input  logic                  RESET,

    // Interface de entrada (Domínio CLK_A)
    input  logic                  CLK_A,
    input  logic [DATA_WIDTH-1:0] DATA_IN,
    input  logic                  IN_VALID,
    output logic                  IN_READY,

    // Interface de saída (Domínio CLK_B)
    input  logic                  CLK_B,
    output logic                  RX_DONE,
    input  logic                  OUT_READY,
    output logic [DATA_WIDTH-1:0] DATA_OUT,
    output logic                  OUT_VALID,
    output logic                  OUT_DONE
);
    // Sinais internos de reset sincronizado
    logic reset_sender;
    logic reset_receiver;

    // Sinaisde comunicação entre Sender e Receiver
    logic [DATA_WIDTH-1:0] data_bus;
    logic req;
    logic req_sync;
    logic ack;
    logic ack_sync;

    // Sincronizadores de Reset (um por domínio de clock)
    reset_sync u_rst_sync_a (
        .clk       (CLK_A),
        .async_rst (RESET),
        .sync_rst  (reset_sender)
    );

    reset_sync u_rst_sync_b (
        .clk       (CLK_B),
        .async_rst (RESET),
        .sync_rst  (reset_receiver)
    );

    // Sincronizadores de 2 flip-flops para REQ e ACK
    sync_2ff u_sync_req (
        .clk   (CLK_B),
        .rst   (reset_receiver),
        .d_in  (req),
        .d_out (req_sync)
    );

    sync_2ff u_sync_ack (
        .clk   (CLK_A),
        .rst   (reset_sender),
        .d_in  (ack),
        .d_out (ack_sync)
    );

    // Bloco Transmissor (Domínio CLK_A)
    sender #(
        .DATA_WIDTH (DATA_WIDTH),
        .NUM_WORDS  (NUM_WORDS)
    ) u_sender (
        .clk      (CLK_A),
        .rst      (reset_sender),
        .data_in  (DATA_IN),
        .in_valid (IN_VALID),
        .in_ready (IN_READY),
        .data_bus (data_bus),
        .req      (req),
        .ack_sync (ack_sync)
    );

    // Bloco Receptor (Domínio CLK_B)
    receiver #(
        .DATA_WIDTH (DATA_WIDTH),
        .NUM_WORDS  (NUM_WORDS)
    ) u_receiver (
        .clk       (CLK_B),
        .rst       (reset_receiver),
        .data_bus  (data_bus),
        .req_sync  (req_sync),
        .ack       (ack),
        .rx_done   (RX_DONE),
        .out_ready (OUT_READY),
        .data_out  (DATA_OUT),
        .out_valid (OUT_VALID),
        .out_done  (OUT_DONE)
    );
endmodule