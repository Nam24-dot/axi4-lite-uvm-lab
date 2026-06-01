module axi4lite_master (
  input logic ACLK, input logic ARESETn,
  input logic req_valid, output logic req_ready, input logic req_write,
  input logic [7:0] req_addr, input logic [31:0] req_wdata, input logic [3:0] req_strb,
  output logic rsp_valid, output logic [31:0] rsp_rdata, output logic [1:0] rsp_resp,
  output logic [7:0] AWADDR, output logic AWVALID, input logic AWREADY,
  output logic [31:0] WDATA, output logic [3:0] WSTRB, output logic WVALID, input logic WREADY,
  input logic [1:0] BRESP, input logic BVALID, output logic BREADY,
  output logic [7:0] ARADDR, output logic ARVALID, input logic ARREADY,
  input logic [31:0] RDATA, input logic [1:0] RRESP, input logic RVALID, output logic RREADY
);
  typedef enum logic [2:0] {IDLE, SEND_W, WAIT_B, SEND_AR, WAIT_R} state_t;
  state_t state;
  assign req_ready = (state == IDLE);
  always_ff @(posedge ACLK or negedge ARESETn) begin
    if (!ARESETn) begin
      state<=IDLE; AWADDR<=0; AWVALID<=0; WDATA<=0; WSTRB<=0; WVALID<=0;
      BREADY<=0; ARADDR<=0; ARVALID<=0; RREADY<=0; rsp_valid<=0; rsp_rdata<=0; rsp_resp<=0;
    end else begin
      rsp_valid <= 0;
      case (state)
        IDLE: if (req_valid) begin
          if (req_write) begin AWADDR<=req_addr; WDATA<=req_wdata; WSTRB<=req_strb; AWVALID<=1; WVALID<=1; state<=SEND_W; end
          else begin ARADDR<=req_addr; ARVALID<=1; state<=SEND_AR; end
        end
        SEND_W: if (AWREADY && WREADY) begin AWVALID<=0; WVALID<=0; BREADY<=1; state<=WAIT_B; end
        WAIT_B: if (BVALID) begin rsp_resp<=BRESP; rsp_valid<=1; BREADY<=0; state<=IDLE; end
        SEND_AR: if (ARREADY) begin ARVALID<=0; RREADY<=1; state<=WAIT_R; end
        WAIT_R: if (RVALID) begin rsp_rdata<=RDATA; rsp_resp<=RRESP; rsp_valid<=1; RREADY<=0; state<=IDLE; end
      endcase
    end
  end
endmodule

