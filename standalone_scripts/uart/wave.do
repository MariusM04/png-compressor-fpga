onerror {resume}

quietly WaveActivateNextPane {} 0

add wave -divider "TESTBENCH"
add wave -noupdate sim:/uart_tb/clk
add wave -noupdate sim:/uart_tb/rst_n
add wave -noupdate sim:/uart_tb/uart_rx_i
add wave -noupdate sim:/uart_tb/uart_tx_o
add wave -noupdate sim:/uart_tb/received_data

add wave -divider "UART CONTROLLER"
add wave -noupdate -r sim:/uart_tb/dut/*

add wave -divider "UART RX"
add wave -noupdate -r sim:/uart_tb/dut/u_uart_rx/*

add wave -divider "IMAGE BUFFER"
add wave -noupdate -r sim:/uart_tb/dut/u_image_buffer/*

add wave -divider "UART TX"
add wave -noupdate -r sim:/uart_tb/dut/u_uart_tx/*

TreeUpdate [SetDefaultTree]
configure wave -namecolwidth 220
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ns} {5000 ns}