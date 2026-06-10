class max_retry_cnt_test extends ethernet_mac_base_test;
  `uvm_component_utils(max_retry_cnt_test)

  // -----------------------------
  // Sequences
  // -----------------------------
  eth_core_cfg_seq    cfg_seq;
  wb_slave_sequence   wb_slave_seq;
   phy_col_seq txseq;
   reg_seq seq;
  function new(string name = "max_retry_cnt_test",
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
    txseq        = phy_col_seq::type_id::create("txseq");
    //-------------------------------------------
    // Bind RAL
    //-------------------------------------------
       cfg_seq.reg_model=env_h.reg_blk_h;
     cfg_seq.randomize();    

    // Directed Sanity Configuration
    //-------------------------------------------
    cfg_seq.duplex_mode = eth_core_cfg_seq::HALF_DUPLEX;

    // MAC
    //cfg_seq.mac_addr = 48'h0022_3344_5566;

    // HASH
    //cfg_seq.hash_val = 64'hAAAA_BBBB_CCCC_DDDD;

    //-------------------------------------------
    // TX BD Setup
    //-------------------------------------------
    cfg_seq.num_tx_bd   = 1;
    cfg_seq.tx_mem_base = 32'h1000_0000;
    cfg_seq.pkt_len_q   = '{170,128};

    txseq.col_cnt=16;
    txseq.col=1;
    
    $display("Starting CFG RANDOM Test");

    phase.raise_objection(this);

    //-------------------------------------------
    // Parallel Environment Bring-Up
    //-------------------------------------------
    fork
       begin
      // Rand Config Sequence (Wishbone Master via RAL)
      cfg_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
      end
      // WB Slave (Memory model)
      wb_slave_seq.start(env_h.wb_slv_agent_h.sequencer);
      // TX PHY BFM
      txseq.start(env_h.tx_phy_agent_h.sequencer);

    join_none


    $display($time," CFG RANDOM running ");

    phase.phase_done.set_drain_time(this, 165000);

    phase.drop_objection(this);

  endtask

endclass
