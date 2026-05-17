onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider <NULL>
add wave -noupdate /tb_full_hd/uut/clk_i
add wave -noupdate /tb_full_hd/uut/rst_ni
add wave -noupdate /tb_full_hd/uut/img_pixel_i
add wave -noupdate /tb_full_hd/uut/valid_i
add wave -noupdate /tb_full_hd/uut/DCT_pixel_o
add wave -noupdate /tb_full_hd/uut/valid_o
add wave -noupdate /tb_full_hd/uut/pixel_center
add wave -noupdate /tb_full_hd/uut/pixel_idx
add wave -noupdate /tb_full_hd/uut/start_dct
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {20995764562 ps} 0}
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
WaveRestoreZoom {20990237668 ps} {21055658048 ps}
