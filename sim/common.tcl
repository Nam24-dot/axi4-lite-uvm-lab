if {[file exists work]} { vdel -all }
if {[info exists env(QUESTA_HOME)]} { set QUESTA_HOME $env(QUESTA_HOME) } else { set QUESTA_HOME "C:/questasim64_10.2c" }
set UVM_HOME "$QUESTA_HOME/verilog_src/uvm-1.1d"
set UVM_DPI "$QUESTA_HOME/uvm-1.1d/win64/uvm_dpi"
vlib work

