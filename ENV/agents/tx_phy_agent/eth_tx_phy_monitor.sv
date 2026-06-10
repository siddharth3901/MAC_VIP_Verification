`ifndef TX_PHY_MONITOR_SV
`define TX_PHY_MONITOR_SV

// Macro to access monitored clocking block
`define mvif vif.mon_cb

class eth_tx_phy_monitor extends uvm_monitor;

  `uvm_component_utils(eth_tx_phy_monitor)

  // ------------------------------------------------------------
  // Virtual Interface Handle
  // ------------------------------------------------------------
  virtual phy_tx_interface vif;

  // ------------------------------------------------------------
  // Analysis Port
  // Used to send monitored transactions to scoreboard
  // ------------------------------------------------------------
  uvm_analysis_port #(eth_phy_seq_item) eth_tx_phy_monitor_analysis_port;

  // ------------------------------------------------------------
  // Sequence Item Handles
  // ------------------------------------------------------------
  eth_phy_seq_item eth_phy_tx_mon_seq_item_h,eth_phy_jam_tx_mon_seq_item_h;

  ////////////////////////////////////////////////////////////////////////
  // Constructor
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_tx_phy_monitor",
                      uvm_component parent = null);

  ////////////////////////////////////////////////////////////////////////
  // UVM Phases
  ////////////////////////////////////////////////////////////////////////
  extern function void build_phase(uvm_phase phase);
  extern task run_phase(uvm_phase phase);

  ////////////////////////////////////////////////////////////////////////
  // Sampling Tasks
  ////////////////////////////////////////////////////////////////////////
  extern task sample();
  extern task sample_data();
  extern task sample_preamble();
  extern task sample_jam();

  ////////////////////////////////////////////////////////////////////////
  // Frame Processing Function
  ////////////////////////////////////////////////////////////////////////
  extern function bit process_frame(byte txd_q[$]);

endclass


// =============================================================
// Constructor
// =============================================================
function eth_tx_phy_monitor::new(string name = "eth_tx_phy_monitor",
                                 uvm_component parent = null);
  super.new(name, parent);
  eth_tx_phy_monitor_analysis_port = new("eth_tx_phy_monitor_analysis_port", this);
endfunction


// =============================================================
// Build Phase
// Retrieves virtual interface from config DB
// =============================================================
function void eth_tx_phy_monitor::build_phase(uvm_phase phase);
  super.build_phase(phase);
  if(!uvm_config_db#(virtual phy_tx_interface)::get(this, "", "vif", vif))
    `uvm_fatal("NOVIF","Virtual interface not set for eth_tx_phy_monitor")
endfunction


// =============================================================
// Run Phase
// Starts sampling task
// =============================================================
task eth_tx_phy_monitor::run_phase(uvm_phase phase);
  sample();
endtask


// =============================================================
// Main Sampling Task
// Handles preamble, data sampling and jam detection
// =============================================================
task eth_tx_phy_monitor::sample();

  bit jam_flag;

  forever begin
    sample_preamble();

    fork
      sample_data();
      begin
        wait(`mvif.col);
        jam_flag = 1;
      end
    join_any

    disable fork;

    if(jam_flag) begin
      sample_jam();
      eth_phy_jam_tx_mon_seq_item_h = eth_phy_seq_item::type_id::create("eth_phy_jam_tx_mon_seq_item_h");

      eth_phy_jam_tx_mon_seq_item_h.preamble_received = 1;
      eth_phy_jam_tx_mon_seq_item_h.sfd_received = 1;
      eth_phy_jam_tx_mon_seq_item_h.jam_recieved = 1;

      jam_flag = 0;

      eth_tx_phy_monitor_analysis_port.write(eth_phy_jam_tx_mon_seq_item_h);
    end
  end

endtask


// =============================================================
// Data Sampling Task
// Reconstructs bytes from nibble-based MII interface
// =============================================================
task eth_tx_phy_monitor::sample_data();

  byte txd_q[$];
  bit [7:0] assembled_byte;
  bit in_frame, nibble_phase;

  while(`mvif.tx_en) begin
    @(`mvif);

    if (`mvif.tx_en && !in_frame) begin
      in_frame = 1;
      txd_q.delete();
    end

    if (`mvif.tx_en && in_frame) begin
      if (!nibble_phase) begin
        assembled_byte[3:0] = {<<{`mvif.txd}};
        `uvm_info(get_name(),$sformatf("assembled lower nibble : %0h original nibble : %0h",assembled_byte[3:0],`mvif.txd),UVM_DEBUG)
        nibble_phase = 1;
      end
      else begin
        assembled_byte[7:4] = {<<{`mvif.txd}};
        `uvm_info(get_name(),$sformatf("assembled higher nibble : %0h original nibble : %0h",assembled_byte[7:4],`mvif.txd),UVM_DEBUG)
        `uvm_info(get_name(),$sformatf("assembled byte : %0h",assembled_byte),UVM_DEBUG)
        txd_q.push_back(assembled_byte);
        nibble_phase = 0;
      end
    end

    if (!`mvif.tx_en && in_frame) begin
      in_frame = 0;
      if(process_frame(txd_q))
        `uvm_info(get_name(),"reception complete",UVM_HIGH)
      else
        `uvm_error(get_name,"frame dropped")
    end
  end

endtask


// =============================================================
// Preamble Sampling Task
// Validates preamble (0x55) and SFD (0xD5)
// =============================================================
task eth_tx_phy_monitor::sample_preamble();

  int nibble_cnt = 0;

  @(posedge `mvif.tx_en);

  if(4'h5 != `mvif.txd)
    `uvm_error(get_name(),$sformatf("incorrect preamble : %0h %0d ",`mvif.txd,nibble_cnt))
  else
    `uvm_info(get_name(),$sformatf("correct preamble : %0h %0d",`mvif.txd,nibble_cnt),UVM_DEBUG)
  nibble_cnt++;

  do begin
    @(`mvif);
    if(4'h5 != `mvif.txd)
      `uvm_error(get_name(),$sformatf("incorrect preamble : %0h %0d",`mvif.txd,nibble_cnt))
    else
      `uvm_info(get_name(),$sformatf("correct preamble : %0h %0d",`mvif.txd,nibble_cnt),UVM_DEBUG)
    nibble_cnt++;
  end
  while(nibble_cnt < 15);

  @(`mvif);
  if(nibble_cnt == 15) begin
    if(4'hd != `mvif.txd)
      `uvm_error(get_name,$sformatf("incorrect sfd : %0h",`mvif.txd))
    else
      `uvm_info(get_name(),$sformatf("correct sfd : %0h",`mvif.txd),UVM_DEBUG)
    nibble_cnt++;
  end

  @(`mvif);

  if(nibble_cnt == 16) begin
    if(4'h5 != `mvif.txd)
      `uvm_error(get_name(),$sformatf("incorrect preamble : %0h %0d ",`mvif.txd,nibble_cnt))
    else
      `uvm_info(get_name(),$sformatf("correct preamble : %0h %0d",`mvif.txd,nibble_cnt),UVM_DEBUG)
    nibble_cnt = 0;
  end

endtask


// =============================================================
// Jam Sampling Task
// Validates 0x9 jam sequence after collision
// =============================================================
task eth_tx_phy_monitor::sample_jam();

  int nibble_count = 0;

  do begin
    @(`mvif);
    if(4'h9 != `mvif.txd)
      `uvm_error(get_name(),$sformatf("incorrect jam : %0h %0d",`mvif.txd,nibble_count))
    else
      `uvm_info(get_name(),$sformatf("correct jam : %0h %0d",`mvif.txd,nibble_count),UVM_DEBUG)
    nibble_count++;
  end
  while(nibble_count < 8);

  @(`mvif);
  if(`mvif.tx_en)
    `uvm_error(get_name(),"after the completion of jam sequence still tx_en is high")

endtask


// =============================================================
// Frame Processing
// Extracts header, payload and CRC from collected bytes
// =============================================================
function bit eth_tx_phy_monitor::process_frame(byte txd_q[$]);

  int idx;

  eth_phy_tx_mon_seq_item_h = eth_phy_seq_item::type_id::create("eth_phy_tx_mon_seq_item_h");

  eth_phy_tx_mon_seq_item_h.preamble_received = 1;
  eth_phy_tx_mon_seq_item_h.sfd_received = 1;

  if (txd_q.size() < 64) begin
    `uvm_error(get_name(),"Frame too short, dropping")
    return 0;
  end

  for (int i = 0; i < 6; i++)
    eth_phy_tx_mon_seq_item_h.dest_addr.push_back(txd_q[idx++]);

  for (int i = 0; i < 6; i++)
    eth_phy_tx_mon_seq_item_h.src_addr.push_back(txd_q[idx++]);

  eth_phy_tx_mon_seq_item_h.length_type[15:8] = txd_q[idx++];
  eth_phy_tx_mon_seq_item_h.length_type[7:0] = txd_q[idx++];

  for (int i = idx; i < txd_q.size() - 4; i++)
    eth_phy_tx_mon_seq_item_h.payload.push_back(txd_q[i]);

  for (int i = 0; i < 4; i++)
    eth_phy_tx_mon_seq_item_h.crc.push_back(
      txd_q[txd_q.size() - 4 + i]);

  `uvm_info(get_name(),$sformatf("received frame :%s",eth_phy_tx_mon_seq_item_h.sprint()),UVM_DEBUG)

  eth_tx_phy_monitor_analysis_port.write(eth_phy_tx_mon_seq_item_h);

  return 1;

endfunction

`endif
