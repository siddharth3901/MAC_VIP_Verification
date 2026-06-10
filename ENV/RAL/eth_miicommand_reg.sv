//------------------------------------------------------------------------------
// Register: eth_miicommand_reg
// Description:
//   UVM register model for Ethernet MII Command Register.
//   This register controls MDIO/MII operations such as read,
//   write, and scan transactions to external PHY devices.
//------------------------------------------------------------------------------
`ifndef ETH_MIICOMMAND_REG
`define ETH_MIICOMMAND_REG

class eth_miicommand_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_miicommand_reg)

  // Register fields
  uvm_reg_field scan;   // Continuous scan operation
  uvm_reg_field read;   // Initiate MII read operation
  uvm_reg_field write;  // Initiate MII write operation

  //--------------------------------------------------------------------------
  // Constructor
  // n  : Register name
  // 32 : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled
  //--------------------------------------------------------------------------
  extern function new(string n="eth_miicommand_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_miicommand_reg::new(string n="eth_miicommand_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_miicommand_reg::build();

  //--------------------------------------------------------------------------
  // Field: scan
  // Width      : 1 bit
  // LSB Pos    : 0
  // Access     : RW
  // Reset      : 1'b0
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Enables continuous scanning of a PHY register.
  //   When set, the MAC repeatedly reads the selected PHY register.
  //--------------------------------------------------------------------------

  scan = uvm_reg_field::type_id::create("scan");
  scan.configure(
      this,
      1,
      0,
      "RW",
      0,
      1'b0,
      1,
      0,
      0
  );


  //--------------------------------------------------------------------------
  // Field: read
  // Width      : 1 bit
  // LSB Pos    : 1
  // Access     : RW
  // Reset      : 1'b0
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Initiates a single MII read operation.
  //   When set, a read transaction is performed on the PHY
  //   specified in the MII Address register.
  //--------------------------------------------------------------------------

  read = uvm_reg_field::type_id::create("read");
  read.configure(
      this,
      1,
      1,
      "RW",
      0,
      1'b0,
      1,
      0,
      0
  );


  //--------------------------------------------------------------------------
  // Field: write
  // Width      : 1 bit
  // LSB Pos    : 2
  // Access     : RW
  // Reset      : 1'b0
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Initiates a single MII write operation.
  //   When set, a write transaction is performed to the PHY
  //   specified in the MII Address register.
  //--------------------------------------------------------------------------

  write = uvm_reg_field::type_id::create("write");
  write.configure(
      this,
      1,
      2,
      "RW",
      0,
      1'b0,
      1,
      0,
      0
  );

endfunction

`endif
