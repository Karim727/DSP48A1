vlib work
vlog dsp48a1.v tb.v reg_mux.v
vsim -voptargs=+acc work.tb
add wave *
run -all
#quit -sim
