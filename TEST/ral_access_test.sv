class ral_access_test extends ethernet_mac_base_test;
  `uvm_component_utils(ral_access_test)
  
  uvm_reg_access_seq seq;
  wb_slave_sequence wb_slave_seq;
  rx_phy_sequence rpseq;
	tx_phy_base_sequence txseq;

  function new(string name = "ral_access_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction
  
  task run_phase(uvm_phase phase);
    seq = uvm_reg_access_seq::type_id::create("seq");
    seq.model=env_h.reg_blk_h;
    txseq = tx_phy_base_sequence::type_id::create("tx_seq");

    $display("starting the ral sequence");
    wb_slave_seq = wb_slave_sequence::type_id::create("wb_slave_seq");
    rpseq = rx_phy_sequence::type_id::create("rpseq");
    phase.raise_objection(this);
     fork
    seq.start(null);
    wb_slave_seq.start(env_h.v_seqr_h.wb_slv_seqr_h);
    rpseq.start(env_h.rx_phy_agent_h.sequencer);
    txseq.start(env_h.tx_phy_agent_h.sequencer);
        join_none
		$display($time,"ok");
    phase.phase_done.set_drain_time(this, 50000);
    phase.drop_objection(this);

  endtask
endclass
