onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider <NULL>
add wave -noupdate /tb_processor/uut/clk_i
add wave -noupdate /tb_processor/uut/rst_ni
add wave -noupdate /tb_processor/uut/img_pixel_i
add wave -noupdate /tb_processor/uut/valid_i
add wave -noupdate -radix decimal /tb_processor/uut/DCT_pixel_o
add wave -noupdate /tb_processor/uut/valid_o
add wave -noupdate /tb_processor/uut/pixel_center
add wave -noupdate /tb_processor/uut/pixel_idx
add wave -noupdate /tb_processor/uut/start_dct
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {5155000 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 224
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
WaveRestoreZoom {0 ps} {65420380 ps}
