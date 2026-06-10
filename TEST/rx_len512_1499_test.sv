class rx_len512_1499_test extends ethernet_mac_base_test;

  `uvm_component_utils(rx_len512_1499_test)

  eth_core_cfg_seq        cfg_seq;
  wb_slave_sequence       wb_slave_seq;
  rx_all_frame_len_seq    frame_seq;
  tx_phy_base_sequence    txseq;

  function new(string name="rx_len512_1499_test",
               uvm_component parent=null);
    super.new(name,parent);
  endfunction


  task run_phase(uvm_phase phase);

    cfg_seq      = eth_core_cfg_seq::type_id::create("cfg_seq");
    wb_slave_seq = wb_slave_sequence::type_id::create("wb_slave_seq");
    txseq        = tx_phy_base_sequence::type_id::create("txseq");

    cfg_seq.reg_model = env_h.reg_blk_h;
    cfg_seq.randomize();

    cfg_seq.duplex_mode = eth_core_cfg_seq::HALF_DUPLEX;
    cfg_seq.mac_addr    = 48'h0022_3344_5566;
    cfg_seq.num_tx_bd   = 64;

    cfg_seq.num_rx_bd   = 1;
    cfg_seq.rx_mem_base = 32'h100;
    cfg_seq.rx_buf_len  = 1536;
    cfg_seq.maxfl_v     = 48'h600;
    cfg_seq.txen        = 0;

    phase.raise_objection(this);

    fork
      wb_slave_seq.start(env_h.wb_slv_agent_h.sequencer);
      txseq.start(env_h.tx_phy_agent_h.sequencer);

      begin
        cfg_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
        #500;

          frame_seq = rx_all_frame_len_seq::type_id::create("frame_seq");
          frame_seq.frame_mode = rx_all_frame_len_seq::LEN_512_1499;
          frame_seq.start(env_h.rx_phy_agent_h.sequencer);
      end
    join_none

    #100000;
    ->rst_assert;
    #500;

    phase.drop_objection(this);

  endtask

endclass

