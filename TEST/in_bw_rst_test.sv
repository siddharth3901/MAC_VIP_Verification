class in_bw_rst_test extends ethernet_mac_base_test;
  `uvm_component_utils(in_bw_rst_test)
  
  reg_seq seq;
  wb_slave_sequence wb_slave_seq;
  rx_phy_sequence rpseq;
  tx_phy_col_seq txseq;
  in_bw_rst_seq rst_seq;

  function new(string name = "in_bw_rst_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction
  
  task run_phase(uvm_phase phase);
    seq = reg_seq::type_id::create("seq");
    txseq = tx_phy_col_seq::type_id::create("seq");
    rst_seq = in_bw_rst_seq::type_id::create("rst_seq");
    wb_slave_seq = wb_slave_sequence::type_id::create("wb_slave_seq");
    rpseq = rx_phy_sequence::type_id::create("rpseq");
    phase.raise_objection(this);
     fork
      seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
      wb_slave_seq.start(env_h.wb_slv_agent_h.sequencer);
      txseq.start(env_h.tx_phy_agent_h.sequencer);
     join_none

		     #100000;
		     ->rst_assert;
    phase.drop_objection(this);
  endtask
endclass
