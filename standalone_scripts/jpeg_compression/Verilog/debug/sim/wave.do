onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_counter/clk
add wave -noupdate /tb_counter/rst_n
add wave -noupdate /tb_counter/img_pixel
add wave -noupdate /tb_counter/valid_in
add wave -noupdate /tb_counter/dct_pixel
add wave -noupdate /tb_counter/valid_out
add wave -noupdate /tb_counter/i
add wave -noupdate -divider <NULL>
add wave -noupdate /tb_counter/uut/S_IDLE
add wave -noupdate /tb_counter/uut/S_CALC
add wave -noupdate /tb_counter/uut/S_DONE
add wave -noupdate /tb_counter/uut/clk_i
add wave -noupdate /tb_counter/uut/rst_ni
add wave -noupdate /tb_counter/uut/img_pixel_i
add wave -noupdate /tb_counter/uut/DCT_pixel_o
add wave -noupdate /tb_counter/uut/valid_i
add wave -noupdate /tb_counter/uut/valid_o
add wave -noupdate /tb_counter/uut/state
add wave -noupdate /tb_counter/uut/pixel_count
add wave -noupdate /tb_counter/uut/pixel_idx
add wave -noupdate /tb_counter/uut/u_cnt
add wave -noupdate /tb_counter/uut/v_cnt
add wave -noupdate /tb_counter/uut/result_reg
add wave -noupdate /tb_counter/uut/Accumulation
add wave -noupdate /tb_counter/uut/valid_out_reg
add wave -noupdate /tb_counter/uut/pixel_center
add wave -noupdate /tb_counter/uut/cos_val_1
add wave -noupdate /tb_counter/uut/cos_val_2
add wave -noupdate /tb_counter/uut/x
add wave -noupdate /tb_counter/uut/y
add wave -noupdate /tb_counter/uut/current_product
add wave -noupdate /tb_counter/uut/next_accumulation
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {3892635 ps} 0}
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
WaveRestoreZoom {909495 ps} {27786439 ps}
