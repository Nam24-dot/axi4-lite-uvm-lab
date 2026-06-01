module axi4lite_slave (
  input logic ACLK, input logic ARESETn,
  input logic [7:0] AWADDR, input logic AWVALID, output logic AWREADY,
  input logic [31:0] WDATA, input logic [3:0] WSTRB, input logic WVALID, output logic WREADY,
  output logic [1:0] BRESP, output logic BVALID, input logic BREADY,
  input logic [7:0] ARADDR, input logic ARVALID, output logic ARREADY,
  output logic [31:0] RDATA, output logic [1:0] RRESP, output logic RVALID, input logic RREADY
);
  logic [31:0] registers [0:15];
  integer index;
  wire write_fire = AWVALID && AWREADY && WVALID && WREADY;
  wire read_fire  = ARVALID && ARREADY;
  assign AWREADY = !BVALID;
  assign WREADY  = !BVALID;
  assign ARREADY = !RVALID;
  always_ff @(posedge ACLK or negedge ARESETn) begin
    if (!ARESETn) begin
      BVALID <= 0; BRESP <= 0; RVALID <= 0; RDATA <= 0; RRESP <= 0;
      for (index=0; index<16; index=index+1) registers[index] <= 0;
    end else begin
      if (write_fire) begin
        if (AWADDR[1:0] != 0 || AWADDR[7:6] != 0) BRESP <= 2'b10;
        else begin
          BRESP <= 0;
          if (WSTRB[0]) registers[AWADDR[5:2]][7:0]   <= WDATA[7:0];
          if (WSTRB[1]) registers[AWADDR[5:2]][15:8]  <= WDATA[15:8];
          if (WSTRB[2]) registers[AWADDR[5:2]][23:16] <= WDATA[23:16];
          if (WSTRB[3]) registers[AWADDR[5:2]][31:24] <= WDATA[31:24];
        end
        BVALID <= 1;
      end else if (BVALID && BREADY) BVALID <= 0;
      if (read_fire) begin
        if (ARADDR[1:0] != 0 || ARADDR[7:6] != 0) begin RRESP <= 2'b10; RDATA <= 0; end
        else begin RRESP <= 0; RDATA <= registers[ARADDR[5:2]]; end
        RVALID <= 1;
      end else if (RVALID && RREADY) RVALID <= 0;
    end
  end
endmodule

