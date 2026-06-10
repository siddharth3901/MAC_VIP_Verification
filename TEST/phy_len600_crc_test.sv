class phy_len600_crc_test extends ethernet_mac_base_test;
  `uvm_component_utils(phy_len600_crc_test)

  //---------------------------------
  // Sequences
  //---------------------------------
  eth_core_cfg_seq   cfg_seq;
  wb_slave_sequence  wb_slave_seq;
  phy_len600_crc_seq frame_seq;
  tx_phy_base_sequence txseq;


  function new(string name = "phy_len600_crc_test",
               uvm_component parent = null);
    super.new(name,parent);
  endfunction


  //--------------------------------------------------
  // RUN PHASE
  //--------------------------------------------------
  task run_phase(uvm_phase phase);

    //-------------------------------------------
    // Create Sequences
    //-------------------------------------------
    cfg_seq      = eth_core_cfg_seq::type_id::create("cfg_seq");
    wb_slave_seq = wb_slave_sequence::type_id::create("wb_slave_seq");
    frame_seq    = phy_len600_crc_seq::type_id::create("frame_seq");
		txseq = tx_phy_base_sequence::type_id::create("seq");


    //-------------------------------------------
    // Bind RAL
    //-------------------------------------------
    cfg_seq.reg_model = env_h.reg_blk_h;
    cfg_seq.randomize();

    //-------------------------------------------
    // MAC Configuration
    //-------------------------------------------
    cfg_seq.duplex_mode = eth_core_cfg_seq::HALF_DUPLEX;

    // Must match destination MAC in sequence
    cfg_seq.mac_addr = 48'h0022_3344_5566;
    cfg_seq.num_tx_bd = 64;
    //-------------------------------------------
    // RX BD Setup
    //-------------------------------------------
    cfg_seq.num_rx_bd   = 1;
    cfg_seq.rx_mem_base = 32'h0000_0100;
    cfg_seq.rx_buf_len  = 1536;   // enough for 1536 payload frame
    cfg_seq.maxfl_v = 48'h600;
    cfg_seq.txen = 0;

    $display("Starting phy_len600_crc_test");

    phase.raise_objection(this);


    //-------------------------------------------
    // Parallel Bring-up
    //-------------------------------------------
    fork

      //---------------------------------
      // MAC Config
      //---------------------------------


      //---------------------------------
      // WB Slave Memory Model
      //---------------------------------
      wb_slave_seq.start(env_h.wb_slv_agent_h.sequencer);
      txseq.start(env_h.tx_phy_agent_h.sequencer);

      //---------------------------------
      // RX PHY drives frame
      //---------------------------------
      begin
      cfg_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
       #500;
        frame_seq.start(env_h.rx_phy_agent_h.sequencer);
      end

    join_none


    $display($time, " phy_len600_crc_test running ");
		#100000;

    ->rst_assert;

		#500;
    //phase.phase_done.set_drain_time(this, 100000);
    phase.drop_objection(this);

  endtask

endclass

