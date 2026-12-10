module sender #(
    parameter int DATA_WIDTH = 16,
    parameter int NUM_WORDS  = 16,
    parameter int ADDR_WIDTH = $clog2(NUM_WORDS)
) (
    input  logic                  clk,
    input  logic                  rst,

    // Interface externa de entrada
    input  logic [DATA_WIDTH-1:0] data_in,
    input  logic                  in_valid,
    output logic                  in_ready,

    // Interface interna CDC
    output logic [DATA_WIDTH-1:0] data_bus,
    output logic                  req,
    input  logic                  ack_sync
);
    // Estados da Máquina de Moore
    typedef enum logic [2:0] {
        S_WAIT_DATA = 3'd0, // Espera dado externo (in_ready = 1)
        S_SAVE_WORD = 3'd1, // Grava data_in em mem[cnt] e avança cnt
        S_PREP      = 3'd2, // Carrega mem[cnt] no barramento data_bus
        S_REQ_HIGH  = 3'd3, // Sobe req = 1 e espera ack_sync = 1
        S_REQ_LOW   = 3'd4, // Baixa req = 0 e espera ack_sync = 0
        S_NEXT_WORD = 3'd5  // Avança cnt para enviar próxima palavra
    } state_t;

    state_t state, next_state;

    // Sinais de ligação entre FSM  e Datapath
    logic ultimo;
    logic wr_en;
    logic load_bus;
    logic step_cnt;

    // Registradores do Datapath
    logic [DATA_WIDTH-1:0] mem [0:NUM_WORDS-1];
    logic [ADDR_WIDTH-1:0] cnt;

    assign ultimo = (cnt == ADDR_WIDTH'(NUM_WORDS - 1));

   
    // REGISTRADOR DE ESTADO
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            state <= S_WAIT_DATA;
        else
            state <= next_state;
    end


    // TRANSIÇÕES ENTRE ESTADOS 
    always_comb begin
        next_state = state;

        case (state)
            S_WAIT_DATA: begin
                if (in_valid)
                    next_state = S_SAVE_WORD;
            end

            S_SAVE_WORD: begin
                if (ultimo)
                    next_state = S_PREP;
                else
                    next_state = S_WAIT_DATA;
            end

            S_PREP: begin
                next_state = S_REQ_HIGH;
            end

            S_REQ_HIGH: begin
                if (ack_sync)
                    next_state = S_REQ_LOW;
            end

            S_REQ_LOW: begin
                if (!ack_sync)
                    next_state = S_NEXT_WORD;
            end

            S_NEXT_WORD: begin
                if (ultimo)
                    next_state = S_WAIT_DATA;
                else
                    next_state = S_PREP;
            end

            default: next_state = S_WAIT_DATA;
        endcase
    end

   
    //SAÍDAS DE MOORE 
    always_comb begin
        in_ready = 1'b0;
        wr_en    = 1'b0;
        load_bus = 1'b0;
        req      = 1'b0;
        step_cnt = 1'b0;

        case (state)
            S_WAIT_DATA: begin
                in_ready = 1'b1;
            end

            S_SAVE_WORD: begin
                wr_en    = 1'b1;
                step_cnt = 1'b1;
            end

            S_PREP: begin
                load_bus = 1'b1;
            end

            S_REQ_HIGH: begin
                req = 1'b1;
            end

            S_REQ_LOW: begin
                req = 1'b0;
            end

            S_NEXT_WORD: begin
                step_cnt = 1'b1;
            end
        endcase
    end


    //DATAPATH 
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt      <= '0;
            data_bus <= '0;
        end else begin
            if (wr_en)
                mem[cnt] <= data_in;

            if (load_bus)
                data_bus <= mem[cnt];

            if (step_cnt)
                cnt <= cnt + 1'b1;
        end
    end
endmodule