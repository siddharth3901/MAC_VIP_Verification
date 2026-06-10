class eth_core_rand_cfg_seq extends eth_core_cfg_seq;
  `uvm_object_utils(eth_core_rand_cfg_seq)

  //-------------------------------------------------
  // Constructor
  //-------------------------------------------------
  function new(string name="eth_core_rand_cfg_seq");
    super.new(name);
  endfunction
  constraint default_cfg_enable_c {
     default_cfg_enable == 0;
  }

endclass



class rand_test extends ethernet_mac_base_test;
  `uvm_component_utils(rand_test)

  // -----------------------------
  // Sequences
  // -----------------------------
  eth_core_rand_cfg_seq    cfg_rand_seq;
  wb_slave_sequence   wb_slave_seq;
  rx_phy_sequence     rpseq;
  phy_col_seq txseq;

  function new(string name = "rand_test",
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
    cfg_rand_seq = eth_core_rand_cfg_seq::type_id::create("cfg_rand_seq");

    wb_slave_seq = wb_slave_sequence::type_id::create("wb_slave_seq");
    rpseq        = rx_phy_sequence::type_id::create("rpseq");
    txseq        = phy_col_seq::type_id::create("txseq");


    //-------------------------------------------
    // Bind RAL
    //-------------------------------------------
       cfg_rand_seq.reg_model=env_h.reg_blk_h;
    
    //-------------------------------------------
    // Randomize remaining knobs
    //-------------------------------------------
    assert(cfg_rand_seq.randomize());
    assert(txseq.randomize());


    $display("Starting CFG RANDOM Test");

    phase.raise_objection(this);

    //-------------------------------------------
    // Parallel Environment Bring-Up
    //-------------------------------------------
    fork
       begin
      // Rand Config Sequence (Wishbone Master via RAL)
      cfg_rand_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);

      cfg_rand_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);

      cfg_rand_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);

      cfg_rand_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
      
      cfg_rand_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
      end
      // WB Slave (Memory model)
      wb_slave_seq.start(env_h.wb_slv_agent_h.sequencer);

      // RX PHY BFM
      rpseq.start(env_h.rx_phy_agent_h.sequencer);

      // TX PHY BFM
      txseq.start(env_h.tx_phy_agent_h.sequencer);

    join_none


    $display($time," CFG RANDOM running ");

    phase.phase_done.set_drain_time(this, 165000);

    phase.drop_objection(this);

  endtask

endclass
