class eth_max_tx_bd_seq extends uvm_reg_sequence;
  `uvm_object_utils(eth_max_tx_bd_seq)

  //-------------------------------------------------
  // Constructor
  //-------------------------------------------------
  function new(string name="eth_max_tx_bd_seq");
    super.new(name);
  endfunction

  //-------------------------------------------------
  // Default Config Enable Knob
  //-------------------------------------------------
  rand bit default_cfg_enable;

  constraint default_cfg_enable_c {
    soft default_cfg_enable == 1;
  }

  //-------------------------------------------------
  // Duplex
  //-------------------------------------------------
  typedef enum int { HALF_DUPLEX=0, FULL_DUPLEX=1 } duplex_e;
  rand duplex_e duplex_mode;

  //-------------------------------------------------
  // MODER knobs
  //-------------------------------------------------
  rand bit rxen, txen, nopre, bro, iam, pro, ifg, loopbck;
  rand bit nobckof, exdfr_en, dlycrcen, crcen, hugen, pad, recsmall;

  //-------------------------------------------------
  // IPG
  //-------------------------------------------------
  rand bit use_default_ipg;
  rand int unsigned ipgt_v;
  rand int unsigned ipgr1_v;
  rand int unsigned ipgr2_v;

  //-------------------------------------------------
  // PACKETLEN
  //-------------------------------------------------
  rand int unsigned minfl_v;
  rand int unsigned maxfl_v;

  //-------------------------------------------------
  // COLLCONF
  //-------------------------------------------------
  rand int unsigned maxret_v;
  rand int unsigned collvalid_v;

  //-------------------------------------------------
  // Interrupt mask
  //-------------------------------------------------
  rand bit txb_m, txe_m, rxf_m, rxe_m, busy_m, txc_m, rxc_m;

  //-------------------------------------------------
  // MAC + HASH
  //-------------------------------------------------
  rand bit [47:0] mac_addr;
  rand bit [63:0] hash_val;

  //-------------------------------------------------
  // TX BD Controls
  //-------------------------------------------------
  rand int unsigned num_tx_bd;
  rand bit [31:0] tx_mem_base;
  rand int unsigned pkt_len_q[];

  // Optional TX BD feature bits
  rand bit tx_irq_q[];
  rand bit tx_pad_q[];
  rand bit tx_crc_q[];

  //-------------------------------------------------
  // RX BD Controls
  //-------------------------------------------------
  rand int unsigned num_rx_bd;
  rand bit [31:0] rx_mem_base;
  rand int unsigned rx_buf_len;

  // Optional RX BD feature bits
  rand bit rx_irq_q[];

  //-------------------------------------------------
  // RAL Block
  //-------------------------------------------------
  eth_reg_block reg_model;

  //-------------------------------------------------
  // LEGAL / RANGE CONSTRAINTS ONLY
  //-------------------------------------------------
  constraint bd_c {

    pkt_len_q.size() == num_tx_bd;

    num_tx_bd inside {[1:63]};
    num_rx_bd inside {[1:63]};

    foreach(pkt_len_q[i])
      pkt_len_q[i] inside {[64:1518]};

    rx_buf_len inside {[64:2048]};
  }

  //-------------------------------------------------
  // BD Control Size Constraints
  //-------------------------------------------------
  constraint bd_ctrl_size_c {

    tx_irq_q.size() == num_tx_bd;
    tx_pad_q.size() == num_tx_bd;
    tx_crc_q.size() == num_tx_bd;

    rx_irq_q.size() == num_rx_bd;
  }

  //-------------------------------------------------
  // BD Control Distributions
  //-------------------------------------------------
  constraint tx_bd_ctrl_dist_c {

    foreach(tx_irq_q[i])
      tx_irq_q[i] dist {1 := 30, 0 := 70};

    foreach(tx_pad_q[i])
      tx_pad_q[i] dist {1 := 80, 0 := 20};

    foreach(tx_crc_q[i])
      tx_crc_q[i] dist {1 := 90, 0 := 10};
  }

  constraint rx_bd_ctrl_dist_c {
    foreach(rx_irq_q[i])
      rx_irq_q[i] dist {1 := 30, 0 := 70};
  }

  //-------------------------------------------------
  // IPG Constraints
  //-------------------------------------------------
  constraint legal_ipg_c {
    ipgt_v  inside {[0:127]};
    ipgr1_v inside {[0:127]};
    ipgr2_v inside {[0:127]};
    ipgr1_v <= ipgr2_v;
  }

  //-------------------------------------------------
  // PACKETLEN Constraints
  //-------------------------------------------------
  constraint legal_pktlen_c {
    minfl_v inside {[64:256]};
    maxfl_v inside {[512:16384]};
  }

  //-------------------------------------------------
  // Collision Constraints
  //-------------------------------------------------
  constraint legal_coll_c {

    maxret_v dist {
      0       := 10,
      [1:3]   := 40,
      [4:8]   := 30,
      [9:15]  := 20
    };

    collvalid_v inside {[0:63]};
  }

  //-------------------------------------------------
  // POST RANDOMIZE DEFAULT LOGIC
  //-------------------------------------------------
  function void post_randomize();

    if(default_cfg_enable) begin

      duplex_mode = ($urandom_range(0,99) < 60) ?
                    FULL_DUPLEX : HALF_DUPLEX;

      // MODER DEFAULT
      rxen      = 1;
      txen      = 1;
      pro       = 0;
      ifg       = 0;
      loopbck   = 0;
      nopre     = 0;
      bro       = 0;
      iam       = 0;
      nobckof   = 0;
      exdfr_en  = 0;
      dlycrcen  = 0;
      crcen     = 0;
      hugen     = 0;
      pad       = 0;
      recsmall  = 0;

      // IPG DEFAULT
      use_default_ipg = 1;

      ipgt_v  = (duplex_mode == FULL_DUPLEX) ? 'h15 : 'h12;
      ipgr1_v = 'h0C;
      ipgr2_v = 'h12;

      // Interrupt mask default
      txb_m  = 0;
      txe_m  = 0;
      rxf_m  = 0;
      rxe_m  = 0;
      busy_m = 0;
      txc_m  = 0;
      rxc_m  = 0;

      // BD defaults
      foreach(tx_irq_q[i]) tx_irq_q[i] = 0;
      foreach(tx_pad_q[i]) tx_pad_q[i] = pad;
      foreach(tx_crc_q[i]) tx_crc_q[i] = crcen;

      foreach(rx_irq_q[i]) rx_irq_q[i] = 0;
    end

  endfunction

  //-------------------------------------------------
  // PRINT CONFIG
  //-------------------------------------------------
 function void print_cfg();
    `uvm_info(get_type_name(),
      $sformatf({"\n",
                 "--------------------------------------------------\n",
                 "            ETH CONFIGURATION SUMMARY             \n",
                 "--------------------------------------------------\n",
                 " Duplex Mode   : %s\n",
                 " RX / TX En    : %0b / %0b\n",
                 " CRC / PAD En  : %0b / %0b\n",
                 " Huge / Loopbk : %0b / %0b\n",
                 " Promiscuous   : %0b\n",
                 "--------------------------------------------------\n",
                 " TX BD Count   : %0d\n",
                 " RX BD Count   : %0d\n",
                 "--------------------------------------------------\n",
                 " MAC Address   : %02h:%02h:%02h:%02h:%02h:%02h\n",
                 " HASH Value    : 0x%016h\n",
                 "--------------------------------------------------\n",
                 " MIN Frame Len : %0d\n",
                 " MAX Frame Len : %0d\n",
                 "--------------------------------------------------"},
        (duplex_mode == FULL_DUPLEX) ? "FULL" : "HALF",
        rxen, txen,
        crcen, pad,
        hugen, loopbck,
        pro,
        num_tx_bd,
        num_rx_bd,
        mac_addr[47:40], mac_addr[39:32], mac_addr[31:24],
        mac_addr[23:16], mac_addr[15:8],  mac_addr[7:0],
        hash_val,
        minfl_v,
        maxfl_v
      ), UVM_LOW)
  endfunction
  //-------------------------------------------------
  // BODY
  //-------------------------------------------------
  virtual task body();

    uvm_status_e status;
    uvm_reg_data_t data;

    int ipgt_eff;
    bit [31:0] ptr;
    bit [63:0] bd;
    int i;

    if(reg_model == null)
      `uvm_fatal(get_type_name(),"reg_model is NULL")


    //---------------- TX_BD_NUM ----------------
    reg_model.tx_bd_num.write(status, num_tx_bd);

    //---------------- MAC ADDRESS ----------------
    reg_model.mac_addr0.write(status, mac_addr[31:0]);
    reg_model.mac_addr1.write(status, mac_addr[47:32]);

    //---------------- HASH ----------------
    reg_model.hash0.write(status, hash_val[31:0]);
    reg_model.hash1.write(status, hash_val[63:32]);

    //---------------- IPG ----------------
    ipgt_eff = use_default_ipg ?
              ((duplex_mode==FULL_DUPLEX)? 'h15:'h12) :
              ipgt_v;

    reg_model.ipgt.write(status, ipgt_eff);
    reg_model.ipgr1.write(status, use_default_ipg ? 'h0C : ipgr1_v);
    reg_model.ipgr2.write(status, use_default_ipg ? 'h12 : ipgr2_v);

    //---------------- PACKETLEN ----------------
    data = {minfl_v[15:0], maxfl_v[15:0]};
    reg_model.packetlen.write(status, data);

    //---------------- COLLCONF ----------------
    data = 0;
    data[19:16] = maxret_v;
    data[5:0] = collvalid_v;
    reg_model.collconf.write(status, data);

    //---------------- INT MASK ----------------
    data = {25'd0, rxc_m, txc_m, busy_m, rxe_m, rxf_m, txe_m, txb_m};
    reg_model.int_mask.write(status, data);

    //---------------- TX BD CONFIG ----------------
    ptr = tx_mem_base;
    if(txen)begin
    for(i=0; i<num_tx_bd; i++) begin

      bd = 64'd0;

      bd[63:32] = ptr;
      bd[31:16] = pkt_len_q[i];

      bd[15] = 1;                  // RD
      bd[14] = tx_irq_q[i];        // IRQ
      bd[12] = tx_pad_q[i];        // PAD
      bd[11] = tx_crc_q[i];        // CRC

      if(i == num_tx_bd-1)
        bd[13] = 1;                // WRAP
      reg_model.tx_bd[i].write(status, bd);
      ptr += pkt_len_q[i];
    end
   end
    //---------------- RX BD CONFIG ----------------
    ptr = rx_mem_base;

    for(i=0; i<num_rx_bd; i++) begin

      bd = 64'd0;

      bd[63:32] = ptr;
      bd[15]    = 1;               // E
      bd[14]    = rx_irq_q[i];     // IRQ

      if(i == num_rx_bd-1)
        bd[13] = 0;                // WRAP

      reg_model.rx_bd[i].write(status, bd);
      ptr += rx_buf_len;
    end

    //---------------- MODER ----------------
    data = 0;

    data[10] = (duplex_mode==FULL_DUPLEX);
    data[0]  = rxen;
    data[1]  = txen;
    data[2]  = nopre;
    data[3]  = bro;
    data[4]  = iam;
    data[5]  = pro;
    data[6]  = ifg;
    data[7]  = loopbck;
    data[8]  = nobckof;
    data[9]  = exdfr_en;
    data[12] = dlycrcen;
    data[13] = crcen;
    data[14] = hugen;
    data[15] = pad;
    data[16] = recsmall;

    reg_model.moder.write(status, data);

    print_cfg();

  endtask

endclass
