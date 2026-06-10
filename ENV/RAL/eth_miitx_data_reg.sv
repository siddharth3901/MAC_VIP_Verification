//------------------------------------------------------------------------------
// Register: eth_miitx_data_reg
// Description:
//   UVM register model for Ethernet MII Transmit Data Register.
//   This register holds the 16-bit data to be written to the PHY
//   during an MDIO write transaction.
//------------------------------------------------------------------------------
`ifndef ETH_MIITX_DATA_REG
`define ETH_MIITX_DATA_REG

class eth_miitx_data_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_miitx_data_reg)

  // Register fields
  uvm_reg_field tx_data;  // Data to be transmitted to PHY

  //--------------------------------------------------------------------------
  // Constructor
  // n  : Register name
  // 32 : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled
  //--------------------------------------------------------------------------
  extern function new(string n="eth_miitx_data_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_miitx_data_reg::new(string n="eth_miitx_data_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_miitx_data_reg::build();

  //--------------------------------------------------------------------------
  // Field: tx_data
  // Width      : 16 bits
  // LSB Pos    : 0
  // Access     : RW (Read/Write)
  // Reset      : 16'h0000
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Holds the 16-bit data value that will be written to
  //   the selected PHY register during an MDIO write operation.
  //
  //   Software sequence:
  //     1. Program PHY address (FIAD) and register address (RGAD)
  //     2. Write data into this register
  //     3. Set WRITE bit in MII Command register
  //     4. Wait until BUSY bit clears in MII Status register
  //--------------------------------------------------------------------------

  tx_data = uvm_reg_field::type_id::create("tx_data");
  tx_data.configure(
      this,
      16,
      0,
      "RW",
      0,
      16'h0000,
      1,
      0,
      0
  );

endfunction

`endif
