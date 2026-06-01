interface axi4lite_if(input logic ACLK);
  logic ARESETn;
  logic [7:0] AWADDR; logic AWVALID; logic AWREADY;
  logic [31:0] WDATA; logic [3:0] WSTRB; logic WVALID; logic WREADY;
  logic [1:0] BRESP; logic BVALID; logic BREADY;
  logic [7:0] ARADDR; logic ARVALID; logic ARREADY;
  logic [31:0] RDATA; logic [1:0] RRESP; logic RVALID; logic RREADY;
  logic req_valid; logic req_ready; logic req_write; logic [7:0] req_addr;
  logic [31:0] req_wdata; logic [3:0] req_strb;
  logic rsp_valid; logic [31:0] rsp_rdata; logic [1:0] rsp_resp;
endinterface

