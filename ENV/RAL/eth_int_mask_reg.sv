//------------------------------------------------------------------------------
// Register: eth_int_mask_reg
// Description:
//   UVM register model for Ethernet Interrupt Mask Register.
//   This 32-bit register controls masking of various Ethernet MAC interrupts.
//   A bit set to '1' typically enables masking (interrupt disabled),
//   and '0' allows the interrupt to propagate.
//------------------------------------------------------------------------------
`ifndef ETH_INT_MASK_REG
`define ETH_INT_MASK_REG

class eth_int_mask_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_int_mask_reg)

  // Register fields (Interrupt Mask Bits)
  uvm_reg_field txb_m;   // Transmit Buffer interrupt mask
  uvm_reg_field txe_m;   // Transmit Error interrupt mask
  uvm_reg_field rxb_m;   // Receive Buffer interrupt mask
  uvm_reg_field rxe_m;   // Receive Error interrupt mask
  uvm_reg_field busy_m;  // Busy interrupt mask
  uvm_reg_field txc_m;   // Transmit Control frame interrupt mask
  uvm_reg_field rxc_m;   // Receive Control frame interrupt mask

  //--------------------------------------------------------------------------
  // Constructor
  // name : Register name
  // 32   : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled for this register
  //--------------------------------------------------------------------------
  extern function new(string name="eth_int_mask_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures interrupt mask fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_int_mask_reg::new(string name="eth_int_mask_reg");
  super.new(name, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_int_mask_reg::build();

  //--------------------------------------------------------------------------
  // All fields below:
  // Width      : 1 bit each
  // Access     : RW (Read/Write)
  // Reset      : 1'b0
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //--------------------------------------------------------------------------

  // Bit 0 – TX Buffer Interrupt Mask
  txb_m = uvm_reg_field::type_id::create("txb_m");
  txb_m.configure(this, 1, 0, "RW", 0, 1'b0, 1, 0, 0);

  // Bit 1 – TX Error Interrupt Mask
  txe_m = uvm_reg_field::type_id::create("txe_m");
  txe_m.configure(this, 1, 1, "RW", 0, 1'b0, 1, 0, 0);

  // Bit 2 – RX Buffer Interrupt Mask
  rxb_m = uvm_reg_field::type_id::create("rxb_m");
  rxb_m.configure(this, 1, 2, "RW", 0, 1'b0, 1, 0, 0);

  // Bit 3 – RX Error Interrupt Mask
  rxe_m = uvm_reg_field::type_id::create("rxe_m");
  rxe_m.configure(this, 1, 3, "RW", 0, 1'b0, 1, 0, 0);

  // Bit 4 – Busy Interrupt Mask
  busy_m = uvm_reg_field::type_id::create("busy_m");
  busy_m.configure(this, 1, 4, "RW", 0, 1'b0, 1, 0, 0);

  // Bit 5 – TX Control Frame Interrupt Mask
  txc_m = uvm_reg_field::type_id::create("txc_m");
  txc_m.configure(this, 1, 5, "RW", 0, 1'b0, 1, 0, 0);

  // Bit 6 – RX Control Frame Interrupt Mask
  rxc_m = uvm_reg_field::type_id::create("rxc_m");
  rxc_m.configure(this, 1, 6, "RW", 0, 1'b0, 1, 0, 0);

endfunction

`endif

