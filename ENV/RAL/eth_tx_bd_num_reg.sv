//------------------------------------------------------------------------------
// Register: eth_tx_bd_num_reg
// Description:
//   UVM register model for Ethernet Transmit Buffer Descriptor Number Register.
//   This register defines the number of TX buffer descriptors
//   allocated in the descriptor ring.
//------------------------------------------------------------------------------
`ifndef ETH_TX_BD_NUM_REG
`define ETH_TX_BD_NUM_REG

class eth_tx_bd_num_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_tx_bd_num_reg)

  // Register fields
  uvm_reg_field tx_bd_num;   // Number of TX buffer descriptors

  //--------------------------------------------------------------------------
  // Constructor
  //--------------------------------------------------------------------------
  extern function new(string n="eth_tx_bd_num_reg");

  //--------------------------------------------------------------------------
  // Build method
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor
//------------------------------------------------------------------------------
function eth_tx_bd_num_reg::new(string n="eth_tx_bd_num_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method
//------------------------------------------------------------------------------
function void eth_tx_bd_num_reg::build();

  //--------------------------------------------------------------------------
  // Field: TX_BD_NUM
  // Width      : 8 bits
  // LSB Pos    : 0
  // Access     : RW
  // Reset      : 8'd64
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Specifies the number of transmit buffer descriptors
  //   in the TX descriptor ring.
  //
  //   The value determines how many TX BDs are allocated
  //   before RX BDs begin in memory.
  //
  //   Default value (64):
  //     First 64 descriptors are TX BDs
  //     Remaining descriptors are RX BDs
  //--------------------------------------------------------------------------

  tx_bd_num = uvm_reg_field::type_id::create("tx_bd_num");
  tx_bd_num.configure(
      this,
      8,
      0,
      "RW",
      0,
      8'd64,
      1,
      0,
      0
  );

endfunction

`endif
