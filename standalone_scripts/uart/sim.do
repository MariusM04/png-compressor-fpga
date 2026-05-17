transcript on

if {[file exists work]} {
    vdel -lib work -all
}

vlib work
vmap work work

vlog image_buffer.v
vlog uart_rx.v
vlog uart_tx.v
vlog uart_controller.v
vlog ck_rst_tb.v
vlog uart_tb.v

vsim -voptargs=+acc work.uart_tb

do wave.do

add log -r /*
run -all

wave zoom full