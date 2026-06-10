class tx_bd_max_num_test extends ethernet_mac_base_test;
  `uvm_component_utils(tx_bd_max_num_test)

  // -----------------------------
  // Sequences
  // -----------------------------
  eth_max_tx_bd_seq    cfg_seq;
  wb_slave_sequence   wb_slave_seq;
  tx_phy_base_sequence txseq;

  function new(string name = "tx_bd_max_num",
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
    cfg_seq = eth_max_tx_bd_seq::type_id::create("cfg_seq");
    txseq = tx_phy_base_sequence::type_id::create("txseq");
    wb_slave_seq = wb_slave_sequence::type_id::create("wb_slave_seq");


    //-------------------------------------------
    // Bind RAL
    //-------------------------------------------
     cfg_seq.reg_model=env_h.reg_blk_h;
     cfg_seq.randomize();
    //-------------------------------------------
    // Directed Sanity Configuration
    //-------------------------------------------
    cfg_seq.duplex_mode = eth_max_tx_bd_seq::FULL_DUPLEX;

    // MAC
    cfg_seq.mac_addr = 48'h0022_3344_5566;

    // HASH
    cfg_seq.hash_val = 64'hAAAA_BBBB_CCCC_DDDD;

    //-------------------------------------------
    // TX BD Setup
    //-------------------------------------------
    cfg_seq.num_tx_bd   = 128;
    cfg_seq.tx_mem_base = 32'h0000_0000;
    cfg_seq.pkt_len_q   = '{128{64}};
    cfg_seq.txen=0;

    //-------------------------------------------
    // RX BD Setup
    //-------------------------------------------
    cfg_seq.num_rx_bd   = 0;


    $display("Starting CFG Sanity Test");

    phase.raise_objection(this);

    //-------------------------------------------
    // Parallel Environment Bring-Up
    //-------------------------------------------
    fork
     begin
     // Config Sequence (Wishbone Master via RAL)
     cfg_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
     #500;
     cfg_seq.num_tx_bd = 0;
     cfg_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
     end
     // WB Slave (Memory model)
     wb_slave_seq.start(env_h.wb_slv_agent_h.sequencer);
     // TX PHY BFM
     txseq.start(env_h.tx_phy_agent_h.sequencer);

    join_none


    $display($time," CFG sanity running ");

    phase.phase_done.set_drain_time(this, 25000);

    phase.drop_objection(this);

  endtask

endclass
