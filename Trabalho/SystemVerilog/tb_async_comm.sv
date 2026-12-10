`timescale 1ns/1ps

module tb_async_comm;

    localparam int DATA_WIDTH = 16;
    localparam int NUM_WORDS  = 16;

    // Sinais de interface 
    logic                  RESET;
    logic                  CLK_A;
    logic [DATA_WIDTH-1:0] DATA_IN;
    logic                  IN_VALID;
    logic                  IN_READY;

    logic                  CLK_B;
    logic                  RX_DONE;
    logic                  OUT_READY;
    logic [DATA_WIDTH-1:0] DATA_OUT;
    logic                  OUT_VALID;
    logic                  OUT_DONE;

    logic [DATA_WIDTH-1:0] tx_buffer [0:NUM_WORDS-1];
    int rx_idx;
    int error_count;

    // Instancia do modulo de topo 
    async_comm_top #(
        .DATA_WIDTH (DATA_WIDTH),
        .NUM_WORDS  (NUM_WORDS)
    ) dut (
        .RESET     (RESET),
        .CLK_A     (CLK_A),
        .DATA_IN   (DATA_IN),
        .IN_VALID  (IN_VALID),
        .IN_READY  (IN_READY),
        .CLK_B     (CLK_B),
        .RX_DONE   (RX_DONE),
        .OUT_READY (OUT_READY),
        .DATA_OUT  (DATA_OUT),
        .OUT_VALID (OUT_VALID),
        .OUT_DONE  (OUT_DONE)
    );

    // Clocks assincronos
    initial CLK_A = 1'b0;
    always #5.0 CLK_A = ~CLK_A;  

    initial CLK_B = 1'b0;
    always #8.5 CLK_B = ~CLK_B;   

  
    initial begin
        $dumpfile("/home/asic/ENGG56/Trabalho/Simulacao/tb_async_comm.vcd");
        $dumpvars(0, tb_async_comm);
    end

    // Task para aplicar Reset assincrono
    task automatic apply_reset(input int duration_ns);
        begin
            RESET     <= 1'b1;
            IN_VALID  <= 1'b0;
            OUT_READY <= 1'b0;
            DATA_IN   <= '0;
            #(duration_ns);
            @(negedge CLK_A);
            RESET     <= 1'b0;
            
            repeat (4) @(posedge CLK_A);
            repeat (4) @(posedge CLK_B);
        end
    endtask

    // Task para enviar uma palavra respeitando handshake IN_VALID / IN_READY
    task automatic send_word(input logic [DATA_WIDTH-1:0] word);
        begin
            @(posedge CLK_A);
            while (!IN_READY) begin
                @(posedge CLK_A);
            end
            DATA_IN  <= word;
            IN_VALID <= 1'b1;
            @(posedge CLK_A);
            IN_VALID <= 1'b0;
        end
    endtask

   
    initial begin
        error_count = 0;
        RESET       = 1'b1;
        DATA_IN     = '0;
        IN_VALID    = 1'b0;
        OUT_READY   = 1'b0;

        $display("==========================================================");
        $display("[%0t] INICIO DA SIMULACAO - async_comm_top", $time);
        $display("==========================================================");

   
        // CENARIO 1: Reset inicial e transferencia completa com pausas
        apply_reset(45);

        if (IN_READY !== 1'b1 || RX_DONE !== 1'b0 || OUT_VALID !== 1'b0 || OUT_DONE !== 1'b0) begin
            $display("[ERRO][%0t] Estado pos-reset invalido!", $time);
            error_count++;
        end

      
        for (int i = 0; i < NUM_WORDS; i++) begin
            tx_buffer[i] = 16'h1000 + (i * 16'h0111);
        end

        $display("[%0t] Cenario 1: Enviando 16 palavras no dominio CLK_A", $time);
        for (int i = 0; i < NUM_WORDS; i++) begin
            if (i == 4 || i == 11) begin
                repeat (4) @(posedge CLK_A);
            end
            send_word(tx_buffer[i]);
        end

        // Verifica seIN_READY bloqueia novas escritas apos 16 palavras
        repeat (3) @(posedge CLK_A);
        if (IN_READY !== 1'b0) begin
            $display("[ERRO][%0t] IN_READY deveria ser 0 apos 16 palavras!", $time);
            error_count++;
        end

        // Aguarda sinalizacao de fim de recepcao interna ou RX_DONE
        wait (RX_DONE == 1'b1);
        $display("[%0t] RX_DONE ativado! Todas as 16 palavras cruzaram para CLK_B.", $time);

   
        repeat (3) @(posedge CLK_B);

       
        $display("[%0t] Lendo 16 palavras na interface de saida (CLK_B)", $time);
        rx_idx = 0;
        while (rx_idx < NUM_WORDS) begin
            @(posedge CLK_B);
            if (OUT_VALID) begin
                
                if (rx_idx == 3 || rx_idx == 8 || rx_idx == 14) begin
                    OUT_READY <= 1'b0;
                    repeat (4) @(posedge CLK_B);
                end

                OUT_READY <= 1'b1;
                @(posedge CLK_B);

                if (DATA_OUT !== tx_buffer[rx_idx]) begin
                    $display("[ERRO][%0t] Palavra %0d incorreta! Esperado: 0x%04h | Recebido: 0x%04h",
                             $time, rx_idx, tx_buffer[rx_idx], DATA_OUT);
                    error_count++;
                end else begin
                    $display("[OK][%0t] Palavra %0d conferida: 0x%04h",
                             $time, rx_idx, DATA_OUT);
                end

                rx_idx++;
                OUT_READY <= 1'b0;
            end
        end

        // Verifica sinalizacao de conclusao da leitura ou OUT_DONE
        repeat (2) @(posedge CLK_B);
        if (OUT_DONE !== 1'b1) begin
            $display("[ERRO][%0t] OUT_DONE nao foi ativado apos leitura das 16 palavras!", $time);
            error_count++;
        end else begin
            $display("[%0t] OUT_DONE ativado com sucesso!", $time);
        end

        
        // CENARIO 2: Interrupcao por RESET no meio de uma transmissao
        $display("[%0t] Cenario 2: Testando RESET no meio da operacao", $time);
        apply_reset(35);

        // Envia 5 palavras e aciona RESET abruptamente
        for (int i = 0; i < 5; i++) begin
            send_word(16'hDEAD + i[15:0]);
        end
        #23;
        $display("[%0t] Aplicando RESET durante transferencia incompleta", $time);
        apply_reset(40);

        if (IN_READY !== 1'b1 || RX_DONE !== 1'b0 || OUT_DONE !== 1'b0) begin
            $display("[ERRO][%0t] Falha na recuperacao apos RESET intermediario!", $time);
            error_count++;
        end

   
        // CENARIO 3: Segunda rajada completa pos-reset
        $display("[%0t] Cenario 3: Nova rajada completa de 16 palavras pos-reset", $time);
        for (int i = 0; i < NUM_WORDS; i++) begin
            tx_buffer[i] = 16'hCAFE - i[15:0];
            send_word(tx_buffer[i]);
        end

        wait (RX_DONE == 1'b1);
        rx_idx = 0;
        while (rx_idx < NUM_WORDS) begin
            @(posedge CLK_B);
            if (OUT_VALID) begin
                OUT_READY <= 1'b1;
                @(posedge CLK_B);
                if (DATA_OUT !== tx_buffer[rx_idx]) begin
                    $display("[ERRO][%0t] Cenario 3 - Palavra %0d incorreta! Esperado: 0x%04h | Recebido: 0x%04h",
                             $time, rx_idx, tx_buffer[rx_idx], DATA_OUT);
                    error_count++;
                end
                rx_idx++;
                OUT_READY <= 1'b0;
            end
        end

        repeat (4) @(posedge CLK_B);

        $display("==========================================================");
        if (error_count == 0) begin
            $display("[%0t] SUCESSO: Todos os testes passaram com 0 erros!", $time);
        end else begin
            $display("[%0t] FALHA: Foram encontrados %0d erro(s) na simulacao.", $time, error_count);
        end
        $display("==========================================================");
        $finish;
    end

endmodule
