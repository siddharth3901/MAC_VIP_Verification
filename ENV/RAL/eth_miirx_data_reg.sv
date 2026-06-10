//------------------------------------------------------------------------------
// Register: eth_miirx_data_reg
// Description:
//   UVM register model for Ethernet MII Receive Data Register.
//   This register holds data read from the PHY during
//   an MDIO read transaction.
//------------------------------------------------------------------------------
`ifndef ETH_MIIRX_DATA_REG
`define ETH_MIIRX_DATA_REG

class eth_miirx_data_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_miirx_data_reg)

  // Register fields
  uvm_reg_field rx_data;  // Data received from PHY

  //--------------------------------------------------------------------------
  // Constructor
  // n  : Register name
  // 32 : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled
  //--------------------------------------------------------------------------
  extern function new(string n="eth_miirx_data_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_miirx_data_reg::new(string n="eth_miirx_data_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_miirx_data_reg::build();

  //--------------------------------------------------------------------------
  // Field: rx_data
  // Width      : 16 bits
  // LSB Pos    : 0
  // Access     : RO (Read Only)
  // Reset      : 16'h0000
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Contains the 16-bit data read from the PHY register
  //   after completion of an MDIO read operation.
  //
  //   Software should:
  //     1. Set up PHY address and register address
  //     2. Trigger read via MII Command register
  //     3. Wait for operation completion
  //     4. Read this register to obtain PHY data
  //--------------------------------------------------------------------------

  rx_data = uvm_reg_field::type_id::create("rx_data");
  rx_data.configure(
      this,
      16,
      0,
      "RO",
      0,
      16'h0000,
      1,
      0,
      0
  );

endfunction

`endif
