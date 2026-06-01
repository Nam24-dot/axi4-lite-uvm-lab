module axi4lite_checker (
  input logic ACLK, input logic ARESETn,
  input logic [7:0] AWADDR, input logic AWVALID, input logic AWREADY,
  input logic [31:0] WDATA, input logic [3:0] WSTRB, input logic WVALID, input logic WREADY,
  input logic [1:0] BRESP, input logic BVALID, input logic BREADY,
  input logic [7:0] ARADDR, input logic ARVALID, input logic ARREADY,
  input logic [31:0] RDATA, input logic [1:0] RRESP, input logic RVALID, input logic RREADY
);
  default clocking cb @(posedge ACLK); endclocking
  default disable iff (!ARESETn);
  assert property (AWVALID && !AWREADY |=> AWVALID && $stable(AWADDR)) else $error("AXI4L: AW changed before handshake");
  assert property (WVALID && !WREADY |=> WVALID && $stable({WDATA,WSTRB})) else $error("AXI4L: W changed before handshake");
  assert property (BVALID && !BREADY |=> BVALID && $stable(BRESP)) else $error("AXI4L: B changed before handshake");
  assert property (ARVALID && !ARREADY |=> ARVALID && $stable(ARADDR)) else $error("AXI4L: AR changed before handshake");
  assert property (RVALID && !RREADY |=> RVALID && $stable({RDATA,RRESP})) else $error("AXI4L: R changed before handshake");
endmodule

