//======================================================
// RX Invalid Symbol Sequence + Test
// Drives:
//   rx_dv = 1
//   rx_er = 1
//   rxd   = 4'hE
//======================================================


//======================================================
// Sequence
//======================================================
class rx_invalid_symbol_seq extends uvm_sequence #(eth_phy_seq_item);
  eth_phy_seq_item req;

  `uvm_object_utils(rx_invalid_symbol_seq)

  function new(string name = "rx_invalid_symbol_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info("body", "Entered ...", UVM_LOW)
//     repeat(20)begin
    `uvm_do_with(req, {req.preamble_received==1;
                  req.sfd_received==1;
                  req.payload.size() == 240;
                  req.err == 1;
                  req.after_byte_error == 0;
                  req.error_bytes == 100; 
                  foreach(req.payload[i]){
                    req.payload[i] == 'h77;
                  }
                  })
    `uvm_info(get_type_name(),"PRINTING TRANSACTIONS FROM RX PHY SEQUENCE",UVM_NONE)
    req.print();
  //  end
    `uvm_info("body", "Exiting...", UVM_LOW)
    
  endtask: body

endclass



//======================================================
// Test
//======================================================
class rx_invalid_symbol_test extends ethernet_mac_base_test;

  `uvm_component_utils(rx_invalid_symbol_test)

  // Sequences
  eth_core_cfg_seq      cfg_seq;
  wb_slave_sequence     wb_slave_seq;
  rx_invalid_symbol_seq rx_inv_sym_seq;
	rx_phy_sequence rpseq;

  function new(string name="rx_invalid_symbol_test",
               uvm_component parent=null);
    super.new(name,parent);
  endfunction


  //--------------------------------------------------
  // RUN PHASE
  //--------------------------------------------------
  task run_phase(uvm_phase phase);

    //-------------------------------------------
    // Create sequences
    //-------------------------------------------
    cfg_seq        = eth_core_cfg_seq::type_id::create("cfg_seq");
    wb_slave_seq   = wb_slave_sequence::type_id::create("wb_slave_seq");
    rx_inv_sym_seq = rx_invalid_symbol_seq::type_id::create("rx_inv_sym_seq");
		rpseq = rx_phy_sequence::type_id::create("rpseq");

    //-------------------------------------------
    // Bind RAL
    //-------------------------------------------
    cfg_seq.reg_model = env_h.reg_blk_h;
    cfg_seq.randomize();

    //-------------------------------------------
    // Basic MAC configuration
    //-------------------------------------------
    cfg_seq.duplex_mode = eth_core_cfg_seq::FULL_DUPLEX;
    cfg_seq.mac_addr    = 48'h0022_3344_5566;

		
    cfg_seq.num_tx_bd = 64;
		cfg_seq.txen = 0;

    //-------------------------------------------
    // RX BD Setup
    //-------------------------------------------
    cfg_seq.num_rx_bd   = 2;
    cfg_seq.rx_mem_base = 32'h2000_0000;
    cfg_seq.rx_buf_len  = 256;

    //-------------------------------------------
    // Start Test
    //-------------------------------------------
    phase.raise_objection(this);

    fork

      // WB slave memory model
      wb_slave_seq.start(env_h.wb_slv_agent_h.sequencer);

      // RX invalid symbol injection
      begin
         // MAC configuration
        cfg_seq.start(env_h.v_seqr_h.wb_mst_seqr_h);
        #102;
        rx_inv_sym_seq.start(env_h.rx_phy_agent_h.sequencer);
      end

    join_none

		#7200;

		rpseq.start(env_h.rx_phy_agent_h.sequencer);

    phase.phase_done.set_drain_time(this, 50000);
    phase.drop_objection(this);

  endtask

endclass

