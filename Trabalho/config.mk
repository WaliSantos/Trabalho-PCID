# Configuração do projeto
# Escolha uma plataforma que exista em $(ORFS_FLOW)/platforms.
# Exemplos comuns: nangate45, sky130hd. A disponibilidade depende da instalacao.
export PLATFORM = nangate45
export DESIGN_NAME = async_comm_top

# Diretório raiz do projeto
PROJECT_DIR = /home/asic/ENGG56/Trabalho

# Arquivo RTL
export VERILOG_FILES = $(PROJECT_DIR)/SystemVerilog/reset_sync.sv \
                       $(PROJECT_DIR)/SystemVerilog/sync_2ff.sv \
                       $(PROJECT_DIR)/SystemVerilog/sender.sv \
                       $(PROJECT_DIR)/SystemVerilog/receiver.sv \
                       $(PROJECT_DIR)/SystemVerilog/async_comm_top.sv

# Restricoes temporais 
export SDC_FILE = $(PROJECT_DIR)/async_comm_top.sdc

# Diretorio de trabalho do OpenROAD
export WORK_HOME = $(PROJECT_DIR)/SinteseLogica

# Dimensoes do DIE e do CORE (micrometros)
export DIE_AREA = 0 0 250 250
export CORE_AREA = 10 10 240 240

# Restricoes de posicionamento dos pinos
export IO_CONSTRAINTS = $(PROJECT_DIR)/io_constraints.tcl

export MAX_BUFFER_PERCENT = 50
