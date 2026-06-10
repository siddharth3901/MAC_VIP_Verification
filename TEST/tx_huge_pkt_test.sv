class tx_huge_pkt_test extends ethernet_mac_base_test;
  `uvm_component_utils(tx_huge_pkt_test)

  // -----------------------------
  // Sequences
  // -----------------------------
  eth_core_cfg_seq    cfg_seq;
  wb_slave_sequence   wb_slave_seq;
  rx_phy_sequence     rpseq;
  tx_phy_base_sequence txseq;

  function new(string name = "tx_huge_pkt_test",
               uvm_component parent = null);
    super.new(name,parent);
  endfunction


  //--------------------------------------------------
  // BUILD PHASE
  //--------------------------------------------------
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction


  //--------------------------------------------------
  // RUN PHASE
  //--------------------------------------------------
  task run_phase(uvm_phase phase);

    //-------------------------------------------
    // Create Sequences
    //-------------------------------------------
    cfg_seq = eth_core_cfg_seq::type_id::create("cfg_seq");

    wb_slave_seq = wb_slave_sequence::type_id::create("wb_slave_seq");

    //-------------------------------------------
    // Bind RAL
    //-------------------------------------------
     cfg_seq.reg_model=env_h.reg_blk_h;
     cfg_seq.randomize();
    //-------------------------------------------
    // Directed Configuration
    //-------------------------------------------
    cfg_seq.duplex_mode = eth_core_cfg_seq::FULL_DUPLEX;

    // MAC
    cfg_seq.mac_addr = 48'h0022_3344_5566;

    //-------------------------------------------
    // TX BD Setup
    //-------------------------------------------
    cfg_seq.num_tx_bd   = 1;
    cfg_seq.num_rx_bd = 0;
    cfg_seq.maxfl_v = {16{1'b1}};
    cfg_seq.tx_mem_base = 32'h0000_0000;
    cfg_seq.pkt_len_q   = '{65535};
    cfg_seq.hugen=1;
		cfg_seq.txb_m=1;
		cfg_seq.txe_m=1;
		cfg_seq.tx_irq_q = '{1};


    phase.raise_objection(this);

    //-------------------------------------------
    // Parallel Environment Bring-Up
    //-------------------------------------------
    fork

      // Config Sequence (Wishbone Master via RAL)
      cfg_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);

      // WB Slave (Memory model)
      wb_slave_seq.start(env_h.wb_slv_agent_h.sequencer);
    join_none
    
		#1312000;

		->rst_assert;

		#500;

    phase.drop_objection(this);

  endtask

endclass
