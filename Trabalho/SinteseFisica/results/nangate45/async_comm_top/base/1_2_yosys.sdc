# 1. Definicao dos dois clocks independentes (periodos em ns)
create_clock -name CLK_A -period 10.0 [get_ports CLK_A]
create_clock -name CLK_B -period 14.0 [get_ports CLK_B]

# 2. Relacao assincrona entre os dominios de clock (CDC)
set_clock_groups -asynchronous -group [get_clocks CLK_A] -group [get_clocks CLK_B]

# 3. Ignora caminhos assincronos nos sincronizadores de reset e de controle CDC
set_false_path -from [get_ports RESET]
set_false_path -to [get_pins -hierarchical *rst_sync*/D]
set_false_path -to [get_pins -hierarchical *u_sync_*/D]

# 4. Incerteza de clock e atrasos de I/O apenas para sinais sincronos
set_clock_uncertainty 0.2 [get_clocks {CLK_A CLK_B}]

set_input_delay  2.0 -clock CLK_A [get_ports {DATA_IN[*] IN_VALID}]
set_output_delay 2.0 -clock CLK_A [get_ports {IN_READY}]

set_input_delay  2.0 -clock CLK_B [get_ports {OUT_READY}]
set_output_delay 2.0 -clock CLK_B [get_ports {DATA_OUT[*] OUT_VALID RX_DONE OUT_DONE}]

# Exclui o barramento bundled-data (Sender -> Receiver mem) do reparo de hold/setup no STA
