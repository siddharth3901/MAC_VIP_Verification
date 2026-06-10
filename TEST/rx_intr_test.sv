class rx_intr_test extends ethernet_mac_base_test;
  `uvm_component_utils(rx_intr_test)

  // -----------------------------
  // Sequences
  // -----------------------------
  eth_core_cfg_seq    cfg_seq;
  wb_slave_sequence   wb_slave_seq;
  rx_intr_seq     rpseq;
  tx_phy_base_sequence txseq;

  function new(string name = "rx_intr_test",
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
    rpseq        = rx_intr_seq::type_id::create("rpseq");
    txseq        = tx_phy_base_sequence::type_id::create("txseq");


    //-------------------------------------------
    // Bind RAL
    //-------------------------------------------
     cfg_seq.reg_model=env_h.reg_blk_h;
     cfg_seq.randomize();
    //-------------------------------------------
    // Directed Sanity Configuration
    //-------------------------------------------
    cfg_seq.duplex_mode = eth_core_cfg_seq::HALF_DUPLEX;

    // MAC
    cfg_seq.mac_addr = 48'h0022_3344_5566;

    // HASH
    cfg_seq.hash_val = 64'hAAAA_BBBB_CCCC_DDDD;

    //-------------------------------------------
    // TX BD Setup
    //-------------------------------------------
    cfg_seq.num_tx_bd   = 64;
    //-------------------------------------------
    // RX BD Setup
    //-------------------------------------------
    cfg_seq.num_rx_bd   = 1;
    cfg_seq.rx_mem_base = 32'h0000_0100;
    cfg_seq.rx_buf_len  = 2560;
    cfg_seq.rxe_m= 1;
    cfg_seq.rxf_m = 1;
    cfg_seq.busy_m=1;
    cfg_seq.rx_irq_q='{1};
    cfg_seq.txen=0;
    $display("Starting CFG Sanity Test");

    phase.raise_objection(this);

    //-------------------------------------------
    // Parallel Environment Bring-Up
    //-------------------------------------------
    fork



      // WB Slave (Memory model)
      wb_slave_seq.start(env_h.wb_slv_agent_h.sequencer);

      // RX PHY BFM
      begin
     // Config Sequence (Wishbone Master via RAL)
      cfg_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
       #1500        rpseq.start(env_h.rx_phy_agent_h.sequencer);
      end
      
      txseq.start(env_h.tx_phy_agent_h.sequencer);

    join_none


    $display($time," CFG sanity running ");

		#25000;
		
		->rst_assert;

		#500;
    phase.drop_objection(this);

  endtask

endclass
