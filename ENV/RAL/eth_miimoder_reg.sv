//------------------------------------------------------------------------------
// Register: eth_miimoder_reg
// Description:
//   UVM register model for Ethernet MII Mode Register.
//   This register configures MDIO clock generation and
//   preamble handling for MII/MDIO transactions.
//------------------------------------------------------------------------------
`ifndef ETH_MIIMODER_REG
`define ETH_MIIMODER_REG

class eth_miimoder_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_miimoder_reg)

  // Register fields
  uvm_reg_field clkdiv;  // Clock divider for MDIO clock generation
  uvm_reg_field nopre;   // No preamble enable bit

  //--------------------------------------------------------------------------
  // Constructor
  // n  : Register name
  // 32 : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled
  //--------------------------------------------------------------------------
  extern function new(string n="eth_miimoder_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_miimoder_reg::new(string n="eth_miimoder_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_miimoder_reg::build();

  //--------------------------------------------------------------------------
  // Field: clkdiv
  // Width      : 8 bits
  // LSB Pos    : 0
  // Access     : RW
  // Reset      : 8'h64
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Clock Divider value used to generate the MDIO clock (MDC)
  //   from the system clock.
  //
  //   MDC frequency is derived as:
  //     MDC = System_Clock / (2 * (clkdiv + 1))
  //
  //   Default value (0x64) sets MDC to a safe operating frequency
  //   compliant with IEEE 802.3 MDIO timing requirements.
  //--------------------------------------------------------------------------

  clkdiv = uvm_reg_field::type_id::create("clkdiv");
  clkdiv.configure(
      this,
      8,
      0,
      "RW",
      0,
      8'h64,
      1,
      0,
      0
  );


  //--------------------------------------------------------------------------
  // Field: nopre
  // Width      : 1 bit
  // LSB Pos    : 8
  // Access     : RW
  // Reset      : 1'b0
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   No Preamble enable bit.
  //
  //   When set:
  //     Suppresses the 32-bit preamble during MDIO transactions.
  //
  //   When cleared:
  //     Standard 32-bit preamble (all 1's) is transmitted
  //     before each MDIO frame.
  //--------------------------------------------------------------------------

  nopre = uvm_reg_field::type_id::create("nopre");
  nopre.configure(
      this,
      1,
      8,
      "RW",
      0,
      1'b0,
      1,
      0,
      0
  );

endfunction

`endif
