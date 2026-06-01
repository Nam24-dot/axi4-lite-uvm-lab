do common.tcl
vlog -sv +incdir+$UVM_HOME/src $UVM_HOME/src/uvm_pkg.sv ../rtl/axi4lite_master.sv ../rtl/axi4lite_checker.sv ../tb/axi4lite_if.sv ../tb/axi4lite_master_pkg.sv ../tb/tb_master_dut.sv
vsim -sv_lib $UVM_DPI tb_master_dut
run -all
quit -f
