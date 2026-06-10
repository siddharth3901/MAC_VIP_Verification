`ifndef IN_BW_RST_SEQ_SV
`define IN_BW_RST_SEQ_SV

class in_bw_rst_seq extends uvm_sequence;

  `uvm_object_utils(in_bw_rst_seq)
  `uvm_declare_p_sequencer(ethernet_mac_virtual_sequencer)

	function new (string name="in_bw_rst_seq");
	  super.new("in_bw_rst_seq");
	endfunction

  virtual task body();

	 /*repeat(18)begin
	   @(posedge p_sequencer.intf.phy_tx_if.tx_en);
	 end

	 repeat(100)
	   @(posedge p_sequencer.intf.clk);
    

	 p_sequencer.intf.rst_n = 1; 
	 repeat(40)
	   @(posedge p_sequencer.intf.clk);
	 p_sequencer.intf.rst_n = 0; */

  endtask

endclass

`endif
