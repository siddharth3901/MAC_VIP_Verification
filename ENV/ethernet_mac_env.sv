///////////////////////////////////////////////////////////////////////////////////
// Filename: ethernet_mac_env.sv
///////////////////////////////////////////////////////////////////////////////////

`ifndef ETHERNET_MAC_ENV_SV
`define ETHERNET_MAC_ENV_SV

class ethernet_mac_env extends uvm_env;

  `uvm_component_utils(ethernet_mac_env)

  eth_wb_master_agent            eth_wb_master_agent_h;
  eth_wb_slave_agent             eth_wb_slave_agent_h;
  eth_tx_phy_agent               eth_tx_phy_agent_h;
  eth_rx_phy_agent               eth_rx_phy_agent_h;
  eth_miim_agent                 eth_miim_agent_h;
  eth_reg_block                  eth_reg_block_h;
  eth_wb_master_reg_adapter      eth_wb_master_reg_adapter_h;
  ethernet_mac_scoreboard        ethernet_mac_scoreboard_h;
  ethernet_mac_cov_collector     ethernet_mac_cov_collector_h;
  ethernet_mac_checker           ethernet_mac_checker_h;
  ethernet_mac_virtual_sequencer ethernet_mac_virtual_sequencer_h;
  system_config                  sys_cfg_h;

  ////////////////////////////////////////////////////////////////////////
  // Extern Declarations
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "ethernet_mac_env",
                      uvm_component parent = null);

  extern function void build_phase(uvm_phase phase);

  extern function void connect_phase(uvm_phase phase);

endclass


//////////////////////////////////////////////////////////////////////
// Constructor Definition
//////////////////////////////////////////////////////////////////////
function ethernet_mac_env::new(string name = "ethernet_mac_env",
                               uvm_component parent = null);
  super.new(name, parent);
endfunction


//////////////////////////////////////////////////////////////////////
// Build Phase Definition
//////////////////////////////////////////////////////////////////////
function void ethernet_mac_env::build_phase(uvm_phase phase);
  super.build_phase(phase);
    
  // Create Agents
  eth_wb_master_agent_h = eth_wb_master_agent::type_id::create("eth_wb_master_agent_h", this);

  eth_wb_slave_agent_h = eth_wb_slave_agent::type_id::create("eth_wb_slave_agent_h", this);

  eth_tx_phy_agent_h = eth_tx_phy_agent::type_id::create("eth_tx_phy_agent_h", this);

  eth_rx_phy_agent_h = eth_rx_phy_agent::type_id::create("eth_rx_phy_agent_h", this);

  eth_miim_agent_h = eth_miim_agent::type_id::create("eth_miim_agent_h", this);

  // Create Analysis Components
  ethernet_mac_scoreboard_h = ethernet_mac_scoreboard::type_id::create("ethernet_mac_scoreboard_h", this);

  ethernet_mac_cov_collector_h = ethernet_mac_cov_collector::type_id::create("ethernet_mac_cov_collector_h", this);

  ethernet_mac_checker_h = ethernet_mac_checker::type_id::create("ethernet_mac_checker_h", this);
    
  // Create Virtual Sequencer
  ethernet_mac_virtual_sequencer_h = ethernet_mac_virtual_sequencer::type_id::create("ethernet_mac_virtual_sequencer_h", this);

  // Create RAL
  eth_reg_block_h = eth_reg_block::type_id::create("eth_reg_block_h");

  eth_wb_master_reg_adapter_h = eth_wb_master_reg_adapter::type_id::create("eth_wb_master_reg_adapter_h");
    
  eth_reg_block_h.build();
  eth_reg_block_h.reset();
  eth_reg_block_h.lock_model();

  `ifdef PRINT_RAL_MODEL
    eth_reg_block_h.print();
  `endif
    
  uvm_config_db#(eth_reg_block)::set(null,"*","reg_model",eth_reg_block_h);
    
  // Get System Config
  if(!uvm_config_db#(system_config)::get(this, "", "sys_cfg", sys_cfg_h)) begin
     `uvm_info(get_name(), "System config not found, creating default", UVM_LOW)
     sys_cfg_h = system_config::type_id::create("sys_cfg_h");
  end

  eth_wb_slave_agent_h.eth_reg_block_h = this.eth_reg_block_h;
  ethernet_mac_scoreboard_h.eth_reg_block_h = this.eth_reg_block_h;

endfunction


//////////////////////////////////////////////////////////////////////
// Connect Phase Definition
//////////////////////////////////////////////////////////////////////
function void ethernet_mac_env::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
    
  // Connect Virtual Sequencer
  ethernet_mac_virtual_sequencer_h.eth_wb_master_sequencer_h = eth_wb_master_agent_h.eth_wb_master_sequencer_h;

  ethernet_mac_virtual_sequencer_h.eth_wb_slave_sequencer_h = eth_wb_slave_agent_h.eth_wb_slave_sequencer_h;

  ethernet_mac_virtual_sequencer_h.eth_tx_phy_sequencer_h = eth_tx_phy_agent_h.eth_tx_phy_sequencer_h;

  ethernet_mac_virtual_sequencer_h.eth_rx_phy_sequencer_h = eth_rx_phy_agent_h.eth_rx_phy_sequencer_h;

  ethernet_mac_virtual_sequencer_h.eth_miim_sequencer_h = eth_miim_agent_h.eth_miim_sequencer_h;

  // Connect Scoreboard
  eth_wb_slave_agent_h.eth_wb_slave_monitor_h.eth_wb_slv_mon_to_eth_scb_analysis_port.connect(ethernet_mac_scoreboard_h.eth_wb_slave_monitor_imp);

  eth_wb_master_agent_h.eth_wb_master_monitor_h.eth_wb_master_monitor_analysis_port.connect(ethernet_mac_scoreboard_h.eth_wb_master_monitor_imp);

  eth_tx_phy_agent_h.eth_tx_phy_monitor_h.eth_tx_phy_monitor_analysis_port.connect(ethernet_mac_scoreboard_h.eth_phy_tx_monitor_imp);

  eth_rx_phy_agent_h.eth_rx_phy_monitor_h.eth_rx_phy_monitor_analysis_port.connect(ethernet_mac_scoreboard_h.eth_phy_rx_monitor_imp);

  // Connect Coverage
  eth_wb_master_agent_h.eth_wb_master_monitor_h.eth_wb_master_monitor_analysis_port.connect(ethernet_mac_cov_collector_h.wishbone_master_imp);

  eth_tx_phy_agent_h.eth_tx_phy_monitor_h.eth_tx_phy_monitor_analysis_port.connect(ethernet_mac_cov_collector_h.tx_phy_imp);

  eth_rx_phy_agent_h.eth_rx_phy_monitor_h.eth_rx_phy_monitor_analysis_port.connect(ethernet_mac_cov_collector_h.rx_phy_imp);
    
  // RAL Map Configuration
  eth_reg_block_h.wb_map.set_sequencer(
    .sequencer(eth_wb_master_agent_h.eth_wb_master_sequencer_h),
    .adapter(eth_wb_master_reg_adapter_h)
  );
    
  eth_reg_block_h.wb_map.set_base_addr('h0);
  eth_reg_block_h.wb_map.set_auto_predict(1);

endfunction

`endif
