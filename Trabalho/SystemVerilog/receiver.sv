module receiver #(
    parameter int DATA_WIDTH = 16,
    parameter int NUM_WORDS  = 16,
    parameter int ADDR_WIDTH = $clog2(NUM_WORDS)
) (
    input  logic                  clk,
    input  logic                  rst,
   
    // Interface interna (Handshake + Bundled Data)
    input  logic [DATA_WIDTH-1:0] data_bus,
    input  logic                  req_sync,
    output logic                  ack,
    
    // Interface externa de saída
    output logic                  rx_done,
    input  logic                  out_ready,
    output logic [DATA_WIDTH-1:0] data_out,
    output logic                  out_valid,
    output logic                  out_done
);
    // Os 7 estados da Máquina de Moore
    typedef enum logic [2:0] {
        R_WAIT_REQ     = 3'd0, // Espera REQ subir
        R_CAPTURE_WORD = 3'd1, // Grava data_bus em mem[cnt]
        R_ACK_HIGH     = 3'd2, // Sobe ACK e espera REQ baixar
        R_NEXT_RX      = 3'd3, // Baixa ACK e avança contador
        R_TX_WAIT      = 3'd4, // Apresenta DATA_OUT e espera OUT_READY
        R_TX_NEXT      = 3'd5, // Avança contador para próxima palavra de saída
        R_DONE         = 3'd6  // Fim da transferência das 16 palavras
    } state_t;

    state_t state, next_state;

    // Fios de ligação entre FSM e Datapath
    logic ultimo;
    logic wr_en;
    logic step_cnt;

    // Registradores do Datapath
    logic [DATA_WIDTH-1:0] mem [0:NUM_WORDS-1];
    logic [ADDR_WIDTH-1:0] cnt;

    assign ultimo   = (cnt == ADDR_WIDTH'(NUM_WORDS - 1));
    assign data_out = (state == R_TX_WAIT) ? mem[cnt] : '0;

  
    //REGISTRADOR DE ESTADO
   
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            state <= R_WAIT_REQ;
        else
            state <= next_state;
    end

   
    // TRANSIÇÕES ENTRE ESTADOS 
    
    always_comb begin
        next_state = state;

        case (state)
            R_WAIT_REQ: begin
                if (req_sync)
                    next_state = R_CAPTURE_WORD;
            end

            R_CAPTURE_WORD: begin
                next_state = R_ACK_HIGH;
            end

            R_ACK_HIGH: begin
                if (!req_sync)
                    next_state = R_NEXT_RX;
            end

            R_NEXT_RX: begin
                if (ultimo)
                    next_state = R_TX_WAIT;
                else
                    next_state = R_WAIT_REQ;
            end

            R_TX_WAIT: begin
                if (out_ready) begin
                    if (ultimo)
                        next_state = R_DONE;
                    else
                        next_state = R_TX_NEXT;
                end
            end

            R_TX_NEXT: begin
                next_state = R_TX_WAIT;
            end

            R_DONE: begin
                next_state = R_DONE;
            end

            default: next_state = R_WAIT_REQ;
        endcase
    end

    
    //SAÍDAS DE MOORE 
    
    always_comb begin
        wr_en     = 1'b0;
        ack       = 1'b0;
        step_cnt  = 1'b0;
        rx_done   = 1'b0;
        out_valid = 1'b0;
        out_done  = 1'b0;

        case (state)
            R_WAIT_REQ: begin
                // Aguardando req_sync == 1
            end

            R_CAPTURE_WORD: begin
                wr_en = 1'b1;
            end

            R_ACK_HIGH: begin
                ack = 1'b1;
            end

            R_NEXT_RX: begin
                step_cnt = 1'b1;
            end

            R_TX_WAIT: begin
                rx_done   = 1'b1;
                out_valid = 1'b1;
            end

            R_TX_NEXT: begin
                rx_done  = 1'b1;
                step_cnt = 1'b1;
            end

            R_DONE: begin
                rx_done  = 1'b1;
                out_done = 1'b1;
            end
        endcase
    end

    //DATAPATH (Memória e Contador)
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt <= '0;
        end else begin
            if (wr_en)
                mem[cnt] <= data_bus;

            if (step_cnt)
                cnt <= cnt + 1'b1; 
        end
    end
endmodule