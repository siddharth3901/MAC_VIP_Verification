//============================================================
// Sequence (Lives in Min Length Test File)
//============================================================
class rx_all_frame_len_seq extends uvm_sequence #(eth_phy_seq_item);

  `uvm_object_utils(rx_all_frame_len_seq)

  typedef enum {
    LEN_46,
    LEN_47_127,
    LEN_512_1499,
    LEN_1500,
    LEN_1522
  } frame_len_mode_e;

  rand frame_len_mode_e frame_mode;

  function new(string name="rx_all_frame_len_seq");
    super.new(name);
  endfunction


  function int get_payload_len();

    case(frame_mode)
      LEN_46:        return 46;
      LEN_47_127:    return $urandom_range(47,127);
      LEN_512_1499:  return $urandom_range(512,1499);
      LEN_1500:      return 1500;
			LEN_1522:      return $urandom_range(1502,1506);
      default:       return 46;
    endcase

  endfunction


  virtual task body();

    eth_phy_seq_item req;
    int payload_len;

    req = eth_phy_seq_item::type_id::create("req");

    payload_len = get_payload_len();

    start_item(req);

    assert(req.randomize() with {

      preamble_received == 1;
      sfd_received      == 1;

      dest_addr.size() == 6;
      src_addr.size()  == 6;
      crc.size()       == 4;

      payload.size()   == payload_len;
      length_type      == payload_len;

    });

    finish_item(req);

  endtask

endclass



//============================================================
// Min Length Test
//============================================================
class rx_min_len_test extends ethernet_mac_base_test;

  `uvm_component_utils(rx_min_len_test)

  eth_core_cfg_seq        cfg_seq;
  wb_slave_sequence       wb_slave_seq;
  rx_all_frame_len_seq    frame_seq;
  tx_phy_base_sequence    txseq;


  function new(string name="rx_min_len_test",
               uvm_component parent=null);
    super.new(name,parent);
  endfunction


  task run_phase(uvm_phase phase);

    cfg_seq      = eth_core_cfg_seq::type_id::create("cfg_seq");
    wb_slave_seq = wb_slave_sequence::type_id::create("wb_slave_seq");
    frame_seq    = rx_all_frame_len_seq::type_id::create("frame_seq");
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

        frame_seq.frame_mode = rx_all_frame_len_seq::LEN_46;
        frame_seq.start(env_h.rx_phy_agent_h.sequencer);
      end

    join_none

    #100000;
    ->rst_assert;
    #500;

    phase.drop_objection(this);

  endtask

endclass

