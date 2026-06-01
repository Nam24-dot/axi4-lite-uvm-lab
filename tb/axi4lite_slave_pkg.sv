package axi4lite_slave_pkg;
  import uvm_pkg::*; `include "uvm_macros.svh"
  class axi_item extends uvm_sequence_item;
    rand bit write; rand bit [7:0] addr; rand bit [31:0] data; rand bit [3:0] strb;
    constraint aligned { addr inside {[0:8'h3c]}; addr[1:0]==0; }
    constraint useful { strb inside {[1:15]}; }
    `uvm_object_utils(axi_item)
    function new(string name="axi_item"); super.new(name); endfunction
  endclass
  class axi_seq extends uvm_sequence #(axi_item);
    `uvm_object_utils(axi_seq)
    function new(string name="axi_seq"); super.new(name); endfunction
    task body(); repeat(100) begin req=axi_item::type_id::create("req"); start_item(req); assert(req.randomize()); finish_item(req); end endtask
  endclass
  class axi_driver extends uvm_driver #(axi_item);
    `uvm_component_utils(axi_driver)
    virtual axi4lite_if vif; bit [31:0] model[0:15]; int checks; int errors;
    covergroup slave_coverage;
      direction: coverpoint req.write;
      address: coverpoint req.addr[5:2];
      strobe: coverpoint req.strb;
      direction_x_address: cross direction, address;
    endgroup
    function new(string name,uvm_component parent); super.new(name,parent); slave_coverage=new(); endfunction
    function void build_phase(uvm_phase phase); if(!uvm_config_db#(virtual axi4lite_if)::get(this,"","vif",vif)) `uvm_fatal("NOVIF","axi4lite_if missing") endfunction
    task run_phase(uvm_phase phase);
      vif.AWVALID<=0; vif.WVALID<=0; vif.BREADY<=0; vif.ARVALID<=0; vif.RREADY<=0;
      wait(vif.ARESETn); @(posedge vif.ACLK);
      forever begin
        seq_item_port.get_next_item(req);
        slave_coverage.sample();
        if(req.write) begin
          @(posedge vif.ACLK); vif.AWADDR<=req.addr; vif.AWVALID<=1; vif.WDATA<=req.data; vif.WSTRB<=req.strb; vif.WVALID<=1; vif.BREADY<=1;
          do @(posedge vif.ACLK); while(!(vif.AWREADY&&vif.WREADY));
          vif.AWVALID<=0; vif.WVALID<=0;
          do @(posedge vif.ACLK); while(!vif.BVALID);
          checks++; if(vif.BRESP!=0) begin errors++; `uvm_error("BRESP","unexpected write error") end
          if(req.strb[0]) model[req.addr[5:2]][7:0]=req.data[7:0]; if(req.strb[1]) model[req.addr[5:2]][15:8]=req.data[15:8];
          if(req.strb[2]) model[req.addr[5:2]][23:16]=req.data[23:16]; if(req.strb[3]) model[req.addr[5:2]][31:24]=req.data[31:24];
          @(posedge vif.ACLK); vif.BREADY<=0;
        end else begin
          @(posedge vif.ACLK); vif.ARADDR<=req.addr; vif.ARVALID<=1; vif.RREADY<=1;
          do @(posedge vif.ACLK); while(!vif.ARREADY); vif.ARVALID<=0;
          do @(posedge vif.ACLK); while(!vif.RVALID);
          checks++; if(vif.RRESP!=0 || vif.RDATA!==model[req.addr[5:2]]) begin errors++; `uvm_error("RDATA","read response mismatch") end
          @(posedge vif.ACLK); vif.RREADY<=0;
        end
        seq_item_port.item_done();
      end
    endtask
  endclass
  class axi_slave_test extends uvm_test;
    `uvm_component_utils(axi_slave_test)
    uvm_sequencer#(axi_item) sqr; axi_driver drv;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);sqr=uvm_sequencer#(axi_item)::type_id::create("sqr",this);drv=axi_driver::type_id::create("drv",this);endfunction
    function void connect_phase(uvm_phase phase);drv.seq_item_port.connect(sqr.seq_item_export);endfunction
    task run_phase(uvm_phase phase); axi_seq random_seq; phase.raise_objection(this); random_seq=axi_seq::type_id::create("random_seq"); random_seq.start(sqr); #20ns;
      if(drv.errors==0) `uvm_info("RESULT",$sformatf("AXI4L_SLAVE_DUT_PASS checks=%0d",drv.checks),UVM_NONE) else `uvm_fatal("RESULT","AXI4L_SLAVE_DUT_FAIL") phase.drop_objection(this); endtask
  endclass
endpackage
