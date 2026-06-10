class phy_exs_defer_test extends ethernet_mac_base_test;
  `uvm_component_utils(phy_exs_defer_test)
  
  reg_seq seq;
  wb_slave_sequence wb_slave_seq;
  rx_phy_sequence rpseq;
	phy_exs_defer_seq txseq;

  function new(string name = "phy_exs_defer_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction
  
  task run_phase(uvm_phase phase);
    seq = reg_seq::type_id::create("seq");
    txseq = phy_exs_defer_seq::type_id::create("seq");

    wb_slave_seq = wb_slave_sequence::type_id::create("wb_slave_seq");
    rpseq = rx_phy_sequence::type_id::create("rpseq");
    phase.raise_objection(this);
     fork
    seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
    wb_slave_seq.start(env_h.wb_slv_agent_h.sequencer);
   // rpseq.start(env_h.rx_phy_agent_h.sequencer);
    txseq.start(env_h.tx_phy_agent_h.sequencer);
        join_none

		#1000000;

		->rst_assert;

		#500;

    phase.drop_objection(this);

  endtask
endclass
