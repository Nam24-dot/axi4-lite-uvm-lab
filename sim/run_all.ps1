$ErrorActionPreference = 'Stop'
$vsim = 'C:\questasim64_10.2c\win64\vsim.exe'
& $vsim -c -do run_slave_dut.do
& $vsim -c -do run_master_dut.do

