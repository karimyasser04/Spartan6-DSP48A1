vlib work
vlog top.v testbench.v pipeline_reg.v active_high_dff.v mux4in1.v
vsim -voptargs=+acc work.testbench
add wave *
run -all
#quit -sim