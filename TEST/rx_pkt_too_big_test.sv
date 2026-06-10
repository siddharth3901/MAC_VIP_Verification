class rx_pkt_too_big_test extends ethernet_mac_base_test;
  `uvm_component_utils(rx_pkt_too_big_test)

  // -----------------------------
  // Sequences
  // -----------------------------
  eth_core_cfg_seq    cfg_seq;
  wb_slave_sequence   wb_slave_seq;
  rx_huge_pkt_seq     rpseq;

  function new(string name = "rx_pkt_too_big_test",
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
    rpseq = rx_huge_pkt_seq::type_id::create("rpseq");  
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
    cfg_seq.num_tx_bd = 64;
    cfg_seq.num_rx_bd = 1;
    cfg_seq.maxfl_v = {8{1'b1}};
    cfg_seq.rx_mem_base = 32'h0000_0000;
    cfg_seq.rx_buf_len   = 65535;
    cfg_seq.hugen=0;
    cfg_seq.txen=0;


    phase.raise_objection(this);

    //-------------------------------------------
    // Parallel Environment Bring-Up
    //-------------------------------------------
    fork
      begin
      // Config Sequence (Wishbone Master via RAL)
      cfg_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
      #100;
      rpseq.start(env_h.rx_phy_agent_h.sequencer);
      end
      // WB Slave (Memory model)
      wb_slave_seq.start(env_h.wb_slv_agent_h.sequencer);
    join_none

		#1500000;

		->rst_assert;

		#500;

    phase.drop_objection(this);

  endtask

endclass
