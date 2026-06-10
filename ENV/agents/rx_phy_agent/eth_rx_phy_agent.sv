///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_rx_phy_agent.sv
///////////////////////////////////////////////////////////////////////////////////

`ifndef RX_PHY_AGENT_SV
`define RX_PHY_AGENT_SV

class eth_rx_phy_agent extends uvm_agent;

  `uvm_component_utils(eth_rx_phy_agent)

  // ------------------------------------------------------------
  // Component Handles
  // ------------------------------------------------------------
  eth_rx_phy_driver    eth_rx_phy_driver_h;
  eth_rx_phy_monitor   eth_rx_phy_monitor_h;
  eth_rx_phy_sequencer eth_rx_phy_sequencer_h;
  port_config          cfg;

  ////////////////////////////////////////////////////////////////////////
  // Extern Declarations
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_rx_phy_agent",
                      uvm_component parent = null);

  extern function void build_phase(uvm_phase phase);

  extern function void connect_phase(uvm_phase phase);

endclass


//////////////////////////////////////////////////////////////////////
// Constructor Definition
//////////////////////////////////////////////////////////////////////
function eth_rx_phy_agent::new(string name = "eth_rx_phy_agent",
                               uvm_component parent = null);
  super.new(name, parent);
endfunction


//////////////////////////////////////////////////////////////////////
// Build Phase Definition
//////////////////////////////////////////////////////////////////////
function void eth_rx_phy_agent::build_phase(uvm_phase phase);
  super.build_phase(phase);

  eth_rx_phy_monitor_h = eth_rx_phy_monitor::type_id::create("eth_rx_phy_monitor_h", this);

  if (get_is_active() == UVM_ACTIVE) begin
    eth_rx_phy_driver_h = eth_rx_phy_driver::type_id::create("eth_rx_phy_driver_h", this);

    eth_rx_phy_sequencer_h = eth_rx_phy_sequencer::type_id::create("eth_rx_phy_sequencer_h", this);
  end
endfunction


//////////////////////////////////////////////////////////////////////
// Connect Phase Definition
//////////////////////////////////////////////////////////////////////
function void eth_rx_phy_agent::connect_phase(uvm_phase phase);
  super.connect_phase(phase);

  if (get_is_active() == UVM_ACTIVE) begin
    eth_rx_phy_driver_h.seq_item_port.connect(eth_rx_phy_sequencer_h.seq_item_export);
  end
endfunction

`endif
