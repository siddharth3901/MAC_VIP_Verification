///////////////////////////////////////////////////////////////////////////////////
// Filename: ethernet_mac_scoreboard.sv
//
// Scoreboard (MASTER-driven RAL prediction):
//   - Predicts RAL from Wishbone MASTER writes (regs + BD window)
//   - Tracks TX BD (RD/LEN/PAD/CRC) writes @ 0x400..0x7FF (+0 word)
//   - Accumulates TX payload from MASTER READs to memory (expected)
//   - Collects PHY frame (actual) and compares (CRC ignored)
//
// //////////////////////////////////////////////////////////////////////////////////

`ifndef ETHERNET_MAC_SCOREBOARD_SV
`define ETHERNET_MAC_SCOREBOARD_SV

typedef byte byte_q_t[$];

`uvm_analysis_imp_decl(_eth_wb_slave_monitor_imp)
`uvm_analysis_imp_decl(_eth_wb_master_monitor_imp)
`uvm_analysis_imp_decl(_eth_phy_tx_monitor_imp)
`uvm_analysis_imp_decl(_eth_phy_rx_monitor_imp)

class ethernet_mac_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(ethernet_mac_scoreboard)

  // Analysis imps
  uvm_analysis_imp_eth_wb_slave_monitor_imp  #(eth_wb_seq_item, ethernet_mac_scoreboard) eth_wb_slave_monitor_imp;         // (unused/minimal)
  uvm_analysis_imp_eth_wb_master_monitor_imp #(eth_wb_seq_item, ethernet_mac_scoreboard) eth_wb_master_monitor_imp;  // MASTER is authoritative
  uvm_analysis_imp_eth_phy_tx_monitor_imp    #(eth_phy_seq_item,ethernet_mac_scoreboard) eth_phy_tx_monitor_imp;
  uvm_analysis_imp_eth_phy_rx_monitor_imp    #(eth_phy_seq_item,ethernet_mac_scoreboard) eth_phy_rx_monitor_imp;

  // RAL handle
  eth_reg_block eth_reg_block_h;

  // ---- Cached configuration  ----
  int unsigned minfl = 64;     
  int unsigned maxfl = 1536;   
  bit          moder_pad  = 0; 
  bit          moder_crc   = 1; 
  bit          moder_huge = 0; 
  int          bd;
  int          max_retry_count='hf;
  int mism_frame_bits,mism_frame;
  int pass_frame;

  // Expected vs Actual TX queues (CRC excluded)
  byte_q_t exp_tx_q[$];
  byte_q_t act_rx_q[$];
  byte_q_t act_tx_q[$];
  byte_q_t exp_rx_q[$];

  // In-flight TX (per BD)
  typedef struct {
    bit          collecting;
    int          bd_index;
    int unsigned bd_len;
    bit          bd_pad;
    bit          bd_crc;
    byte_q_t     bytes;
  } inflight_tx_t;

  typedef inflight_tx_t inflight_tx_t_assoc_array[int];
  inflight_tx_t_assoc_array inflight_tx, inflight_tx1; // key: BD index
  inflight_tx_t inf;

  // Address constants (per spec)
  localparam bit [31:0] MODER_ADDR      = 'h00;   
  localparam bit [31:0] PACKETLEN_ADDR  = 'h18;  
  localparam bit [31:0] CTRLMODER_ADDR  = 'h24;  
  localparam bit [31:0] COLLCONF_ADDR   = 'h07;  
  localparam bit [31:0] TX_BD_NUM_ADDR  = 'h20;  

  localparam bit [31:0] BD_BASE         = 'h100; 
  localparam bit [31:0] BD_LAST         = 'h7FF; 
  localparam int        BD_STRIDE       = 2;     
  byte bytes_from_bus[$];
  byte_q_t act;
  bit [8:0] tx_bd_num = 'h40;
  int retry_counter = -1;
  int exp_txns, act_txns , act_rx_txns , exp_rx_txns ;
  int exp_temp_txns;
  int lennn;
 
  bit tx_en;//bit indicating that tx has been enabled
  bit rx_en;//bit indicating that rx has been enabled

  // ------------------------------------------------------------------
  function new(string name="ethernet_mac_scoreboard", uvm_component parent=null);
    super.new(name, parent);
    eth_wb_slave_monitor_imp   = new("eth_wb_slave_monitor_imp",this);
    eth_wb_master_monitor_imp  = new("eth_wb_master_monitor_imp",this);
    eth_phy_tx_monitor_imp     = new("eth_phy_tx_monitor_imp",this);
    eth_phy_rx_monitor_imp     = new("eth_phy_rx_monitor_imp",this);
  endfunction

  function void write_eth_wb_slave_monitor_imp(eth_wb_seq_item item);
    eth_wb_seq_item item_h;
    $cast(item_h,item.clone());

    `uvm_info(get_name(), $sformatf("WB-SLAVE :%s",item_h.sprint()),UVM_FULL)
	  // ----------------- READ PATH -----------------
    // (MAC reading payload -> expected bytes)
    bd = find_collecting_tx_bd();
    if (bd == -1) begin
      `uvm_info(get_name(), "READ before any RD=1 BD; skipping this READ", UVM_HIGH)
    end//bd == -1
    else if(bd != -1 && !item_h.we)begin
        //prep_exp_wishbone(item,inflight_tx[bd].bd_len);
        if(!item_h.we)
          prep_exp_wishbone(item,inflight_tx[bd].bd_len);
        	  
        if (bytes_from_bus.size() == inflight_tx[bd].bd_len) begin
          if (bytes_from_bus.size() < minfl && (moder_pad || inflight_tx[bd].bd_pad)) begin
            for (int k=0; k< (minfl - bytes_from_bus.size()); k++) bytes_from_bus.push_back(8'h00);
          end//if exp.size
					
         if(!item_h.we)
            exp_tx_q.push_back(bytes_from_bus);
	       else 
	         bytes_from_bus.delete();
           inflight_tx[bd].collecting = 0;
        end//bytes_from_bus.size()
     // end//foreach
    end//else
    else begin
      prep_exp_wishbone(item,exp_rx_q[0].size());
      act_rx_q.push_back(bytes_from_bus);
      bytes_from_bus.delete();
	  end
    
  endfunction

  // ------------------------------------------------------------------
  // MASTER side: authoritative source for both REG/BD writes and TX payload reads
  // ------------------------------------------------------------------
function void write_eth_wb_master_monitor_imp(eth_wb_seq_item item_h);
    eth_wb_seq_item item;
    $cast(item,item_h.clone);
    item.set_name("item");
    `uvm_info(get_name(),
    $sformatf("WB-MASTER txn: A=0x%08x WE=%0b beats=%0d",item.addr, item.we, item.data_q.size()), UVM_FULL)

  if (item.we) begin
    // ----------------- WRITE PATH -----------------
    foreach (item.data_q[i]) begin
      bit [31:0] w = item.data_q[i];

      // Predict important regs from MASTER writes
      if (item.addr == MODER_ADDR) begin
        //if (eth_reg_block_h.moder != null) eth_reg_block_h.moder.predict(w, .kind(UVM_PREDICT_DIRECT));
        tx_en = w[1];
        rx_en = w[0];
        moder_pad  = w[15];
        moder_huge = w[14];
        moder_crc  = w[13];
				if(tx_en)begin
				  if(exp_temp_txns)begin
					  exp_txns = exp_temp_txns;
						exp_temp_txns = 0;
					end
				end
        `uvm_info(get_name(),
        $sformatf("PREDICT MODER=0x%08x (PAD=%0b CRC=%0b HUGEN=%0b)",w, moder_pad, moder_crc, moder_huge), UVM_DEBUG)
      end//MODER_ADDR
      if (item.addr == COLLCONF_ADDR) begin
       // if (eth_reg_block_h.collconf != null) eth_reg_block_h.collconf.predict(w, .kind(UVM_PREDICT_DIRECT));
        max_retry_count  = w[19:16];
        `uvm_info(get_name(),
        $sformatf("PREDICT COLLCONF= MAX RETRY COUNT : %0d",max_retry_count), UVM_DEBUG)
      end
      else if (item.addr == PACKETLEN_ADDR) begin
       // if (eth_reg_block_h.packetlen != null) eth_reg_block_h.packetlen.predict(w, .kind(UVM_PREDICT_DIRECT));
        minfl = w[31:16];
        maxfl = w[15:0];
        `uvm_info(get_name(),
          $sformatf("PREDICT PACKETLEN=0x%08x (MINFL=%0d MAXFL=%0d)", w, minfl, maxfl), UVM_DEBUG)
      end//PACKETLEN_ADDR
      else if (item.addr == TX_BD_NUM_ADDR) begin
       // if (eth_reg_block_h.tx_bd_num != null) eth_reg_block_h.tx_bd_num.predict(w, .kind(UVM_PREDICT_DIRECT));
	      tx_bd_num = w[7:0];
        if (tx_bd_num > 8'h80) tx_bd_num = 8'h80;
      end//TX_BD_NUM_ADDR

      if (is_bd_status_addr(item.addr)) begin
        int bd = bd_index_from_addr(item.addr);

        bit          rd     = w[15];
        bit          bd_pad = w[12];
        bit          bd_crc = w[11];
        int unsigned len    = w[31:16];

        `uvm_info(get_name(),
          $sformatf("TX BD%0d STATUS write: LEN=%0d RD=%0b PAD=%0b CRC=%0b",
                    bd, len, rd, bd_pad, bd_crc), UVM_DEBUG)

        if (rd) begin
          inf.collecting = 1;
          inf.bd_index   = bd;
         if(tx_en)begin
	         if( bd < tx_bd_num)begin
					   if(exp_temp_txns)begin
						   exp_txns = exp_temp_txns;
							 exp_temp_txns = 0;
						 end
	           exp_txns++;
	         end
         end
				 else begin
				   if( bd < tx_bd_num)begin
	           exp_temp_txns++;
	         end
				 end
          inf.bd_len     = len;
          inf.bd_pad     = bd_pad;
          inf.bd_crc     = bd_crc;
          inf.bytes.delete();
          inflight_tx[bd] = inf;
          inflight_tx1 = inflight_tx;
          `uvm_info(get_name(), $sformatf("inflight_tx.num()=%0d", inflight_tx.num()), UVM_DEBUG)
          `uvm_info(get_name(), $sformatf("inflight_tx %p", inflight_tx), UVM_DEBUG)
        end//if(rd)
      end//is_bd_status_addr
    end // foreach beat
  end//if

  // This will now execute for both WRITE and READ paths (no early return)
endfunction

  // ------------------------------------------------------------------
  // PHY: assemble ACT TXCT TX bytes (exclude CRC) and enqueue for compare
  // ------------------------------------------------------------------
  function void write_eth_phy_tx_monitor_imp(eth_phy_seq_item item);
	  eth_phy_seq_item item_h;
		$cast(item_h,item.clone());
		item_h.set_name("item_h");
    
		if(!item_h.jam_recieved)begin
      prep_exp_phy(item_h); 
      act_tx_q.push_back(act);
		end
		else begin
		  if(retry_counter <= max_retry_count)
		    retry_counter++;
			else begin
			  `uvm_error(get_name(),$sformatf("we have surpassed the max retry limit : expected retry : %0d actual retry : %0d",max_retry_count,retry_counter))
				act_txns++;
			end//else
		end
    `uvm_info(get_name(), $sformatf("ACT_TX captured: %0d bytes (CRC ignored)", act.size()), UVM_DEBUG)
    act.delete();
  endfunction

  function void write_eth_phy_rx_monitor_imp(eth_phy_seq_item item);
    eth_phy_seq_item item_h;
    $cast(item_h,item.clone());
    item_h.set_name("item_h");

    prep_exp_phy(item_h); 

    exp_rx_q.push_back(act);
    if(rx_en)begin
      exp_rx_txns++;
    end
    act.delete();
    `uvm_info(get_name(), $sformatf("ACT_TX captured: %0d bytes (CRC ignored)", act.size()), UVM_DEBUG)
  endfunction

  // ------------------------------------------------------------------
  task run_phase(uvm_phase phase);
	  byte_q_t exp,act,exp_rx,act_rx; 
    super.run_phase(phase);
		fork
    forever begin
      wait (exp_tx_q.size() > 0 && act_tx_q.size() > 0);

       exp = exp_tx_q.pop_front();
       act = act_tx_q.pop_front();

      if (exp.size() != act.size()) begin
        `uvm_error(get_name(), $sformatf("TX length mismatch: EXP=%0d ACT=%0d", exp.size(), act.size()))
      end

      mism_frame_bits = 0;
      foreach(exp[i])begin
			  if(exp[i] != act[i])begin
				  `uvm_info(get_name,$sformatf("exp : %0h act : %0h ",exp[i],act[i]),UVM_HIGH)
					mism_frame_bits++;
			  end
			  else
				  `uvm_info(get_name,$sformatf("exp : %0h act : %0h",exp[i],act[i]),UVM_DEBUG);
		  	end//foreach
      if (!mism_frame_bits && exp.size()==act.size())begin
        `uvm_info(get_name(), $sformatf("TX frame matched"), UVM_HIGH)
				pass_frame++;
			end
			else begin
			  `uvm_error(get_name(),$sformatf("total missmatched bytes in the frame:%0d",mism_frame_bits))
			  mism_frame++;
			end
			act_txns++;
    end


		forever begin
      wait (exp_rx_q.size() > 0 && act_rx_q.size() > 0);

       exp = exp_rx_q.pop_front();
       act = act_rx_q.pop_front();

      

      if (exp.size() != act.size()) begin
        `uvm_error(get_name(), $sformatf("RX length mismatch: EXP=%0d ACT=%0d", exp.size(), act.size()))
      end

      mism_frame_bits = 0;
      foreach(exp[i])begin
			  if(exp[i] != act[i])begin
				  `uvm_info(get_name,$sformatf("exp [%0d] : %0h act [%0d] : %0h ",i,exp[i],i,act[i]),UVM_HIGH)
					mism_frame_bits++;
			  end
			  else
				  `uvm_info(get_name,$sformatf("exp [%0d] : %0h act [%0d]: %0h",i,exp[i],i,act[i]),UVM_HIGH);
		  	end//foreach
      if (!mism_frame_bits && exp.size()==act.size())begin
        `uvm_info(get_name(), $sformatf("RX frame matched"), UVM_HIGH)
				pass_frame++;
			end
			else begin
			  `uvm_error(get_name(),$sformatf("total missed bytes in the frame:%0d",mism_frame_bits))
			  mism_frame++;
			end
			  act_rx_txns++;
    end

		forever begin
		  phase.raise_objection(this);
			 
			#500;

      fork 
			  wait(exp_txns == act_txns);
				begin
				  #10000000;
					`uvm_error(get_name(),$sformatf("objection timeout : exp_txns : %0d act_txns : %0d",exp_txns,act_txns))
				end
			join_any

			phase.drop_objection(this);
			break;
		end

	  forever begin
		  phase.raise_objection(this);
			 
			#500;

      fork 
			  wait(exp_rx_txns == act_rx_txns);
				begin
				  #10000000;
					`uvm_error(get_name(),$sformatf("objection timeout : exp_rx_txns : %0d act_rx_txns : %0d",exp_rx_txns,act_rx_txns))
				end
			join_any

			phase.drop_objection(this);
			break;
		end
	 
	 join
  endtask
	
function void report_phase(uvm_phase phase);
  int total;
  super.report_phase(phase);

  total = pass_frame + mism_frame;

  `uvm_info(get_name(),
    $sformatf("\n================ SCOREBOARD SUMMARY ================\n\
     Total Frames : %0d\n\
     Pass Frames  : %0d\n\
     Fail Frames  : %0d\n\
=====================================================",
     total, pass_frame, mism_frame),
    UVM_NONE)

  if (mism_frame > 0 || pass_frame < 1)
    `uvm_error(get_name(), "TEST FAILED: Frame mismatches detected")
  else
    `uvm_info(get_name(), "TEST PASSED: All frames matched", UVM_NONE)

  // -------- Queue checks --------
  if (exp_tx_q.size() != 0)
    `uvm_error(get_name(), $sformatf("exp_tx_q NOT empty! size=%0d", exp_tx_q.size()))
  else
    `uvm_info(get_name(), "exp_tx_q empty", UVM_HIGH)

  if (act_tx_q.size() != 0)
    `uvm_error(get_name(), $sformatf("act_tx_q NOT empty! size=%0d", act_tx_q.size()))
  else
    `uvm_info(get_name(), "act_tx_q empty", UVM_HIGH)

  if (exp_rx_q.size() != 0)
    `uvm_error(get_name(), $sformatf("exp_rx_q NOT empty! size=%0d", exp_rx_q.size()))
  else
    `uvm_info(get_name(), "exp_rx_q empty", UVM_HIGH)

  if (act_rx_q.size() != 0)
    `uvm_error(get_name(), $sformatf("act_rx_q NOT empty! size=%0d", act_rx_q.size()))
  else
    `uvm_info(get_name(), "act_rx_q empty", UVM_HIGH)

endfunction

  // ==================== Helpers ====================

  function bit is_bd_addr(bit [31:0] a);
    return (a >= BD_BASE) && (a <= BD_LAST); 
  endfunction

  function bit is_bd_status_addr(bit [31:0] a);
    if (!is_bd_addr(a)) return 0;
    return (((a - BD_BASE) % BD_STRIDE) == 0); 
  endfunction

  function int bd_index_from_addr(bit [31:0] a);
    return (a - BD_BASE) / BD_STRIDE; 
  endfunction

 function int find_collecting_tx_bd();
    int best = -1;
    foreach (inflight_tx[idx]) begin
     if (inflight_tx[idx].collecting) begin
      if (best == -1 || idx < best)begin 
        best = idx;
      end
    end
   end
    return best;
  endfunction
  
	////////////////////////////////////////////////////////////////////////
  // function name : write_wishbone
  // argument : eth_phy_seq_item item
  // description : Analysis implementation write function
  ////////////////////////////////////////////////////////////////////////
  function void prep_exp_wishbone(eth_wb_seq_item item, int length);
	  byte temp_q[$];
    temp_q = {>>8{item.data_q}};

	/*	if((item.data_q.size()*4) != length)
		  if(temp_q.size() > 0) void'(temp_q.pop_front());*/
	  for(int i = 0; i < length && temp_q.size() > 0 ; i++)begin
		  bytes_from_bus.push_back(temp_q.pop_front());
		end

  endfunction

	function void prep_exp_phy(eth_phy_seq_item item);
	  while(item.dest_addr.size > 0)begin
		  act.push_back(item.dest_addr.pop_front());
		end
  
	  while(item.src_addr.size > 0)begin
		  act.push_back(item.src_addr.pop_front());
		end

		act.push_back(item.length_type[15:8]);
		act.push_back(item.length_type[7:0]);

	  while(item.payload.size > 0)begin
		  act.push_back(item.payload.pop_front());
		end

		if(!0)begin
		  while(item.crc.size > 0)begin
		    act.push_back(item.crc.pop_front());
		  end
		end
	endfunction

endclass

`endif
