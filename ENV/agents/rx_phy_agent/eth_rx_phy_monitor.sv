///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_rx_phy_monitor.sv
///////////////////////////////////////////////////////////////////////////////////

`ifndef RX_PHY_MONITOR_SV
`define RX_PHY_MONITOR_SV

`define mvif vif.mon_cb

class eth_rx_phy_monitor extends uvm_monitor;

  `uvm_component_utils(eth_rx_phy_monitor)

  // ------------------------------------------------------------------
  // Virtual Interface
  // ------------------------------------------------------------------
  virtual phy_rx_interface vif;

  // ------------------------------------------------------------------
  // Analysis Port
  // ------------------------------------------------------------------
  uvm_analysis_port #(eth_phy_seq_item) eth_rx_phy_monitor_analysis_port;
  
  bit enable_preamble = 1;

  eth_phy_seq_item eth_phy_rx_mon_seq_item_h;

  ////////////////////////////////////////////////////////////////////////
  // Constructor
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_rx_phy_monitor",
                      uvm_component parent = null);

  ////////////////////////////////////////////////////////////////////////
  // Phases
  ////////////////////////////////////////////////////////////////////////
  extern function void build_phase(uvm_phase phase);
  extern task run_phase(uvm_phase phase);

  ////////////////////////////////////////////////////////////////////////
  // Internal Tasks
  ////////////////////////////////////////////////////////////////////////
  extern task sample();
  extern task sample_data();
  extern task sample_preamble();
  extern task sample_jam();

  ////////////////////////////////////////////////////////////////////////
  // Frame Processing
  ////////////////////////////////////////////////////////////////////////
  extern function bit process_frame(byte rxd_q[$]);

endclass


//////////////////////////////////////////////////////////////////////
// Constructor
//////////////////////////////////////////////////////////////////////
function eth_rx_phy_monitor::new(string name = "eth_rx_phy_monitor",
                                 uvm_component parent = null);
  super.new(name, parent);
  eth_rx_phy_monitor_analysis_port = new("eth_rx_phy_monitor_analysis_port", this);
endfunction


//////////////////////////////////////////////////////////////////////
// Build Phase
//////////////////////////////////////////////////////////////////////
function void eth_rx_phy_monitor::build_phase(uvm_phase phase);
  super.build_phase(phase);

  if(!uvm_config_db#(virtual phy_rx_interface)::get(this, "", "vif", vif))
    `uvm_fatal("NOVIF", "Virtual interface not set for eth_rx_phy_monitor")
endfunction


//////////////////////////////////////////////////////////////////////
// Run Phase
//////////////////////////////////////////////////////////////////////
task eth_rx_phy_monitor::run_phase(uvm_phase phase);
  sample();
endtask


//////////////////////////////////////////////////////////////////////
// Main Sampling Loop
//////////////////////////////////////////////////////////////////////
task eth_rx_phy_monitor::sample();
  forever begin
    sample_preamble();
    sample_data();
  end
endtask


//////////////////////////////////////////////////////////////////////
// Data Sampling
//////////////////////////////////////////////////////////////////////
task eth_rx_phy_monitor::sample_data();

  byte rxd_q[$];
  bit [7:0] assembled_byte;
  bit in_frame, nibble_phase;
    
  while(`mvif.rx_dv) begin
    @(`mvif);

    if (`mvif.rx_dv && !in_frame) begin
      in_frame   = 1;
      rxd_q.delete();
    end

    if (`mvif.rx_dv && in_frame) begin

      if (!nibble_phase) begin
        assembled_byte[3:0] = {`mvif.rxd};

        `uvm_info(get_name(),$sformatf("assembled lower nibble : %0h original nibble : %0h",assembled_byte[3:0],`mvif.rxd),UVM_DEBUG)

        nibble_phase = 1;
      end
      else begin
        assembled_byte[7:4] = {`mvif.rxd};

        `uvm_info(get_name(),$sformatf("assembled higher nibble : %0h original nibble : %0h",assembled_byte[7:4],`mvif.rxd),UVM_DEBUG)

        `uvm_info(get_name(),$sformatf("assembled byte : %0h",assembled_byte),UVM_DEBUG)

        rxd_q.push_back(assembled_byte);
        nibble_phase = 0;
      end
    end

    if (!`mvif.rx_dv && in_frame) begin
      in_frame = 0;

      if(process_frame(rxd_q)) begin
        `uvm_info(get_name(),"reception complete",UVM_HIGH)
      end
      else
        `uvm_error(get_name,"frame dropped")
    end
  end
endtask


//////////////////////////////////////////////////////////////////////
// Preamble + SFD Sampling
//////////////////////////////////////////////////////////////////////
task eth_rx_phy_monitor::sample_preamble();

  int nibble_cnt = 0;
  logic [3:0] nibble;

  @(posedge `mvif.rx_dv);

  if(4'h5 != `mvif.rxd)
    `uvm_error(get_name(),$sformatf("incorrect preamble : %0h %0d ",`mvif.rxd,nibble_cnt))
  else
    `uvm_info(get_name(),$sformatf("correct preamble : %0h %0d",`mvif.rxd,nibble_cnt),UVM_DEBUG)

  nibble_cnt++;

  do begin
    @(`mvif);

    if(4'h5 != `mvif.rxd)
      `uvm_error(get_name(),$sformatf("incorrect preamble : %0h %0d",`mvif.rxd,nibble_cnt))
    else
      `uvm_info(get_name(),$sformatf("correct preamble : %0h %0d",`mvif.rxd,nibble_cnt),UVM_DEBUG)

    nibble_cnt++;

  end while(nibble_cnt < 16);

  @(`mvif);

  if(nibble_cnt == 16) begin
    if(4'hd != `mvif.rxd)
      `uvm_error(get_name,$sformatf("incorrect sfd : %0h",`mvif.rxd))
    else
      `uvm_info(get_name(),$sformatf("correct sfd : %0h",`mvif.rxd),UVM_DEBUG)

    nibble_cnt++;
  end

endtask


//////////////////////////////////////////////////////////////////////
// Jam Sampling
//////////////////////////////////////////////////////////////////////
task eth_rx_phy_monitor::sample_jam();

  int nibble_count = 0;

  do begin
    @(`mvif);

    if(4'h9 != `mvif.rxd)
      `uvm_error(get_name(),$sformatf("incorrect jam : %0h %0d",`mvif.rxd,nibble_count))
    else
      `uvm_info(get_name(),$sformatf("correct jam : %0h %0d",`mvif.rxd,nibble_count),UVM_DEBUG)

    nibble_count++;

  end while(nibble_count < 9);       
			 
  if(`mvif.rx_dv)
    `uvm_error(get_name(),"after the completion of jam sequence still rx_dv is high")

endtask


//////////////////////////////////////////////////////////////////////
// Frame Processing
//////////////////////////////////////////////////////////////////////
function bit eth_rx_phy_monitor::process_frame(byte rxd_q[$]);

  int idx;
  eth_phy_rx_mon_seq_item_h = eth_phy_seq_item::type_id::create("eth_phy_rx_mon_seq_item_h");

  if (rxd_q.size() < 64) begin
    `uvm_error(get_name(),"Frame too short, dropping")
    return 0;
  end

  for (int i = 0; i < 6; i++)
    eth_phy_rx_mon_seq_item_h.dest_addr.push_back(rxd_q[idx++]);

  for (int i = 0; i < 6; i++)
    eth_phy_rx_mon_seq_item_h.src_addr.push_back(rxd_q[idx++]);

  eth_phy_rx_mon_seq_item_h.length_type[15:8] = rxd_q[idx++];
  eth_phy_rx_mon_seq_item_h.length_type[7:0]  = rxd_q[idx++];

  for (int i = idx; i < rxd_q.size() - 4; i++)
    eth_phy_rx_mon_seq_item_h.payload.push_back(rxd_q[i]);

  for (int i = 0; i < 4; i++)
    eth_phy_rx_mon_seq_item_h.crc.push_back(rxd_q[rxd_q.size() - 4 + i]);

  `uvm_info(get_name(),$sformatf("received frame :%s",eth_phy_rx_mon_seq_item_h.sprint()),UVM_FULL)

  eth_rx_phy_monitor_analysis_port.write(eth_phy_rx_mon_seq_item_h);

  return 1;

endfunction

`endif
