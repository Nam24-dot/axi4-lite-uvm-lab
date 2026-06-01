package axi4lite_master_pkg;
  import uvm_pkg::*; `include "uvm_macros.svh"
  class axi_master_item extends uvm_sequence_item;
    rand bit write; rand bit[7:0] addr; rand bit[31:0] data; rand bit[3:0] strb; rand bit[31:0] slave_rdata;
    constraint aligned {addr inside {[0:8'h3c]};addr[1:0]==0;} constraint useful {strb inside {[1:15]};}
    `uvm_object_utils(axi_master_item) function new(string name="axi_master_item");super.new(name);endfunction
  endclass
  class axi_master_seq extends uvm_sequence#(axi_master_item);
    `uvm_object_utils(axi_master_seq) function new(string name="axi_master_seq");super.new(name);endfunction
    task body();repeat(80)begin req=axi_master_item::type_id::create("req");start_item(req);assert(req.randomize());finish_item(req);end endtask
  endclass
  class axi_reactive_slave_driver extends uvm_driver#(axi_master_item);
    `uvm_component_utils(axi_reactive_slave_driver)
    virtual axi4lite_if vif; int checks;int errors;
    covergroup master_coverage;
      direction: coverpoint req.write;
      address: coverpoint req.addr[5:2];
      strobe: coverpoint req.strb;
      direction_x_address: cross direction,address;
    endgroup
    function new(string name,uvm_component parent);super.new(name,parent);master_coverage=new();endfunction
    function void build_phase(uvm_phase phase);if(!uvm_config_db#(virtual axi4lite_if)::get(this,"","vif",vif))`uvm_fatal("NOVIF","axi4lite_if missing")endfunction
    task run_phase(uvm_phase phase);
      vif.req_valid<=0;vif.AWREADY<=0;vif.WREADY<=0;vif.BVALID<=0;vif.BRESP<=0;vif.ARREADY<=0;vif.RVALID<=0;vif.RRESP<=0;vif.RDATA<=0;
      wait(vif.ARESETn);@(posedge vif.ACLK);
      forever begin seq_item_port.get_next_item(req);master_coverage.sample();do @(posedge vif.ACLK);while(!vif.req_ready);
        vif.req_valid<=1;vif.req_write<=req.write;vif.req_addr<=req.addr;vif.req_wdata<=req.data;vif.req_strb<=req.strb;@(posedge vif.ACLK);vif.req_valid<=0;
        if(req.write)begin do @(posedge vif.ACLK);while(!(vif.AWVALID&&vif.WVALID));checks++;if({vif.AWADDR,vif.WDATA,vif.WSTRB}!={req.addr,req.data,req.strb})begin errors++;`uvm_error("MASTER_W","write mismatch")end
          vif.AWREADY<=1;vif.WREADY<=1;@(posedge vif.ACLK);vif.AWREADY<=0;vif.WREADY<=0;vif.BRESP<=0;vif.BVALID<=1;do @(posedge vif.ACLK);while(!vif.BREADY);#1ns;
          if(!vif.rsp_valid||vif.rsp_resp!=0)begin errors++;`uvm_error("MASTER_RSP","write response mismatch")end
          vif.BVALID<=0;
        end else begin do @(posedge vif.ACLK);while(!vif.ARVALID);checks++;if(vif.ARADDR!==req.addr)begin errors++;`uvm_error("MASTER_R","address mismatch")end
          vif.ARREADY<=1;@(posedge vif.ACLK);vif.ARREADY<=0;vif.RDATA<=req.slave_rdata;vif.RRESP<=0;vif.RVALID<=1;do @(posedge vif.ACLK);while(!vif.RREADY);#1ns;
          if(!vif.rsp_valid||vif.rsp_rdata!==req.slave_rdata)begin errors++;`uvm_error("MASTER_RSP","read data mismatch")end
          vif.RVALID<=0;
        end
        seq_item_port.item_done();end
    endtask
  endclass
  class axi_master_test extends uvm_test;
    `uvm_component_utils(axi_master_test) uvm_sequencer#(axi_master_item)sqr;axi_reactive_slave_driver drv;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);sqr=uvm_sequencer#(axi_master_item)::type_id::create("sqr",this);drv=axi_reactive_slave_driver::type_id::create("drv",this);endfunction
    function void connect_phase(uvm_phase phase);drv.seq_item_port.connect(sqr.seq_item_export);endfunction
    task run_phase(uvm_phase phase);axi_master_seq random_seq;phase.raise_objection(this);random_seq=axi_master_seq::type_id::create("random_seq");random_seq.start(sqr);#20ns;
      if(drv.errors==0)`uvm_info("RESULT",$sformatf("AXI4L_MASTER_DUT_PASS checks=%0d",drv.checks),UVM_NONE)else`uvm_fatal("RESULT","AXI4L_MASTER_DUT_FAIL")phase.drop_objection(this);endtask
  endclass
endpackage
