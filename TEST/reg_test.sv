class reg_test extends ethernet_mac_base_test;
  `uvm_component_utils(reg_test)
  
  reg_seq seq;
  wb_slave_sequence wb_slave_seq;
  rx_phy_sequence rpseq;
	tx_phy_base_sequence txseq;

  function new(string name = "reg_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction
  
  task run_phase(uvm_phase phase);
    seq = reg_seq::type_id::create("seq");
    txseq = tx_phy_base_sequence::type_id::create("seq");

    wb_slave_seq = wb_slave_sequence::type_id::create("wb_slave_seq");
    rpseq = rx_phy_sequence::type_id::create("rpseq");
    phase.raise_objection(this);
     fork
    seq.start(`WB_MAS_SEQR);
    wb_slave_seq.start(`WB_SLV_SEQR);
    rpseq.start(`RX_SEQR);
    txseq.start(`TX_SEQR);
        join_none
    //phase.phase_done.set_drain_time(this, 25000);
    phase.drop_objection(this);

  endtask
endclass
