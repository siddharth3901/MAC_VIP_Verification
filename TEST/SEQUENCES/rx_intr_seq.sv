class rx_intr_seq extends uvm_sequence #(eth_phy_seq_item);

  `uvm_object_utils(rx_intr_seq)


  function new(string name="rx_intr_seq");
    super.new(name);
  endfunction




  //-------------------------------------------------
  // Sequence Body
  //-------------------------------------------------
  virtual task body();

    eth_phy_seq_item req;
    byte frame_bytes[$];
    bit [31:0] crc_val;

    req = eth_phy_seq_item::type_id::create("req");

    start_item(req);

    assert(req.randomize() with {

      preamble_received == 1;
      sfd_received      == 1;

      // Destination MAC fixed
      dest_addr.size() == 6;
      dest_addr[0] == 8'h00;
      dest_addr[1] == 8'h22;
      dest_addr[2] == 8'h33;
      dest_addr[3] == 8'h44;
      dest_addr[4] == 8'h55;
      dest_addr[5] == 8'h66;

      src_addr.size()  == 6;
      crc.size()       == 4;

      payload.size()   == 16'h0100;
      length_type      == 16'h0100;

    });



    finish_item(req);

  endtask

endclass

