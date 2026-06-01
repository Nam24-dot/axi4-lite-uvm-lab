`timescale 1ns/1ps
module tb_master_dut;
 import uvm_pkg::*;import axi4lite_master_pkg::*;logic ACLK=0;axi4lite_if axi(ACLK);always #5ns ACLK=~ACLK;
 axi4lite_master dut(.ACLK(ACLK),.ARESETn(axi.ARESETn),.req_valid(axi.req_valid),.req_ready(axi.req_ready),.req_write(axi.req_write),.req_addr(axi.req_addr),.req_wdata(axi.req_wdata),.req_strb(axi.req_strb),.rsp_valid(axi.rsp_valid),.rsp_rdata(axi.rsp_rdata),.rsp_resp(axi.rsp_resp),.AWADDR(axi.AWADDR),.AWVALID(axi.AWVALID),.AWREADY(axi.AWREADY),.WDATA(axi.WDATA),.WSTRB(axi.WSTRB),.WVALID(axi.WVALID),.WREADY(axi.WREADY),.BRESP(axi.BRESP),.BVALID(axi.BVALID),.BREADY(axi.BREADY),.ARADDR(axi.ARADDR),.ARVALID(axi.ARVALID),.ARREADY(axi.ARREADY),.RDATA(axi.RDATA),.RRESP(axi.RRESP),.RVALID(axi.RVALID),.RREADY(axi.RREADY));
 axi4lite_checker protocol_checker(.ACLK(ACLK),.ARESETn(axi.ARESETn),.AWADDR(axi.AWADDR),.AWVALID(axi.AWVALID),.AWREADY(axi.AWREADY),.WDATA(axi.WDATA),.WSTRB(axi.WSTRB),.WVALID(axi.WVALID),.WREADY(axi.WREADY),.BRESP(axi.BRESP),.BVALID(axi.BVALID),.BREADY(axi.BREADY),.ARADDR(axi.ARADDR),.ARVALID(axi.ARVALID),.ARREADY(axi.ARREADY),.RDATA(axi.RDATA),.RRESP(axi.RRESP),.RVALID(axi.RVALID),.RREADY(axi.RREADY));
 initial begin axi.ARESETn=0;repeat(4)@(posedge ACLK);axi.ARESETn=1;end initial begin uvm_config_db#(virtual axi4lite_if)::set(null,"*","vif",axi);run_test("axi_master_test");end
 initial begin #100us;$fatal(1,"AXI4-Lite master DUT watchdog timeout");end
endmodule
