`timescale 1ns/1ps
module tb_slave_dut;
 import uvm_pkg::*;import axi4lite_slave_pkg::*;logic ACLK=0;axi4lite_if axi(ACLK);always #5ns ACLK=~ACLK;
 axi4lite_slave dut(.ACLK(ACLK),.ARESETn(axi.ARESETn),.AWADDR(axi.AWADDR),.AWVALID(axi.AWVALID),.AWREADY(axi.AWREADY),.WDATA(axi.WDATA),.WSTRB(axi.WSTRB),.WVALID(axi.WVALID),.WREADY(axi.WREADY),.BRESP(axi.BRESP),.BVALID(axi.BVALID),.BREADY(axi.BREADY),.ARADDR(axi.ARADDR),.ARVALID(axi.ARVALID),.ARREADY(axi.ARREADY),.RDATA(axi.RDATA),.RRESP(axi.RRESP),.RVALID(axi.RVALID),.RREADY(axi.RREADY));
 axi4lite_checker protocol_checker(.ACLK(ACLK),.ARESETn(axi.ARESETn),.AWADDR(axi.AWADDR),.AWVALID(axi.AWVALID),.AWREADY(axi.AWREADY),.WDATA(axi.WDATA),.WSTRB(axi.WSTRB),.WVALID(axi.WVALID),.WREADY(axi.WREADY),.BRESP(axi.BRESP),.BVALID(axi.BVALID),.BREADY(axi.BREADY),.ARADDR(axi.ARADDR),.ARVALID(axi.ARVALID),.ARREADY(axi.ARREADY),.RDATA(axi.RDATA),.RRESP(axi.RRESP),.RVALID(axi.RVALID),.RREADY(axi.RREADY));
 initial begin axi.ARESETn=0;repeat(4)@(posedge ACLK);axi.ARESETn=1;end initial begin uvm_config_db#(virtual axi4lite_if)::set(null,"*","vif",axi);run_test("axi_slave_test");end
 initial begin #100us;$fatal(1,"AXI4-Lite slave DUT watchdog timeout");end
endmodule
