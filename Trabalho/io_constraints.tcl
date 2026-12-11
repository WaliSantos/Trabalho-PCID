# Entradas do dominio CLK_A na borda esquerda
set_io_pin_constraint -pin_names {CLK_A RESET IN_VALID DATA_IN[*]} -region left:*

# Saidas do dominio CLK_A na borda inferior
set_io_pin_constraint -pin_names {IN_READY} -region bottom:*

# Entradas e saidas do dominio CLK_B na borda direita
set_io_pin_constraint -pin_names {CLK_B OUT_READY OUT_VALID RX_DONE OUT_DONE DATA_OUT[*]} -region right:*
