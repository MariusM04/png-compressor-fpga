onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_counter/clk
add wave -noupdate /tb_counter/rst_n
add wave -noupdate /tb_counter/img_pixel
add wave -noupdate /tb_counter/valid_in
add wave -noupdate /tb_counter/dct_pixel
add wave -noupdate /tb_counter/valid_out
add wave -noupdate /tb_counter/i
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {95535247695 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {1801903280 ps} {109268040023 ps}
