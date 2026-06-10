//------------------------------------------------------------------------------
// Register: eth_miiaddress_reg
// Description:
//   UVM register model for Ethernet MII Address Register.
//   This register is used to specify the PHY address and
//   the register address during MII/MDIO transactions.
//------------------------------------------------------------------------------
`ifndef ETH_MIIADDRESS_REG
`define ETH_MIIADDRESS_REG

class eth_miiaddress_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_miiaddress_reg)

  // Register fields
  uvm_reg_field fiad;  // PHY (MII) device address field
  uvm_reg_field rgad;  // PHY register address field

  //--------------------------------------------------------------------------
  // Constructor
  // n  : Register name
  // 32 : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled for this register
  //--------------------------------------------------------------------------
  extern function new(string n="eth_miiaddress_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_miiaddress_reg::new(string n="eth_miiaddress_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_miiaddress_reg::build();

  //--------------------------------------------------------------------------
  // Field: rgad
  // Width      : 5 bits
  // LSB Pos    : 0
  // Access     : RW (Read/Write)
  // Reset      : 5'h00
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Register Address field.
  //   Selects which register inside the PHY device is accessed
  //   during an MII/MDIO read or write transaction.
  //--------------------------------------------------------------------------

  rgad = uvm_reg_field::type_id::create("rgad");
  rgad.configure(
      this,     // parent register
      5,        // number of bits
      0,        // LSB position
      "RW",     // access type
      0,        // volatile
      5'h00,    // reset value
      1,        // has reset
      0,        // is randomizable
      0         // individually accessible
  );


  //--------------------------------------------------------------------------
  // Field: fiad
  // Width      : 5 bits
  // LSB Pos    : 8
  // Access     : RW (Read/Write)
  // Reset      : 5'h00
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   PHY Address field.
  //   Selects which external PHY device is accessed on the MII/MDIO bus.
  //--------------------------------------------------------------------------

  fiad = uvm_reg_field::type_id::create("fiad");
  fiad.configure(
      this,     // parent register
      5,        // number of bits
      8,        // LSB position
      "RW",     // access type
      0,        // volatile
      5'h00,    // reset value
      1,        // has reset
      0,        // is randomizable
      0         // individually accessible
  );

endfunction

`endif
