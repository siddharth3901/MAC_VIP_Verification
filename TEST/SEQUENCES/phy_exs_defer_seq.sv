`ifndef PHY_EXS_DEFER_SEQ
`define PHY_EXS_DEFER_SEQ

class phy_exs_defer_seq extends uvm_sequence;

	`uvm_object_utils(phy_exs_defer_seq)
	`uvm_declare_p_sequencer(eth_tx_phy_sequencer)

	function new(string name="phy_exs_defer_seq");
	  super.new(name);
  endfunction

  virtual task body();
    p_sequencer.vif.col = 1'b0;
    p_sequencer.vif.crs = 1'b0;
	  //@(posedge p_sequencer.vif.tx_en);
		 
		`uvm_info(get_name(),"started the phy transaction",UVM_DEBUG)

	   repeat(10)
		 @(posedge p_sequencer.vif.clk);
		 p_sequencer.vif.crs <= 1;


		//@(negedge p_sequencer.vif.tx_en);
		`uvm_info(get_name(),"finished the phy transaction",UVM_DEBUG)

  endtask

endclass

`endif
