class phy_rx_broadcast_seq extends uvm_sequence #(eth_phy_seq_item);

  `uvm_object_utils(phy_rx_broadcast_seq)

  // ------------------------------------------------
  // CRC control bit (NEW)
  // ------------------------------------------------
  rand bit crc_valid = 1;   // default = valid CRC

  // SOFT constraint → default valid
   constraint crc_valid_soft_c {
     soft crc_valid == 1;
    }
  function new(string name="phy_rx_broadcast_seq");
    super.new(name);
  endfunction


  //-------------------------------------------------
  // Ethernet CRC32 Calculation
  //-------------------------------------------------
  function automatic bit [31:0] eth_crc32(byte data_q[$]);
    bit [31:0] crc;
    crc = 32'hFFFFFFFF;

    foreach (data_q[i]) begin
      bit [7:0] d = data_q[i];
      repeat (8) begin
        bit mix = crc[0] ^ d[0];
        crc = crc >> 1;
        if (mix)
          crc ^= 32'hEDB88320;
        d = d >> 1;
      end
    end

    return ~crc;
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
      dest_addr[0] == 8'hFF;
      dest_addr[1] == 8'hFF;
      dest_addr[2] == 8'hFF;
      dest_addr[3] == 8'hFF;
      dest_addr[4] == 8'hFF;
      dest_addr[5] == 8'hFF;

      src_addr.size()  == 6;
      crc.size()       == 4;

      payload.size()   == 16'h05EE;
      length_type      == 16'h05EE;

    });


    //-------------------------------------------------
    // Build Frame Bytes For CRC
    //-------------------------------------------------
    frame_bytes.delete();

    foreach(req.dest_addr[i])
      frame_bytes.push_back(req.dest_addr[i]);

    foreach(req.src_addr[i])
      frame_bytes.push_back(req.src_addr[i]);

    frame_bytes.push_back(req.length_type[15:8]);
    frame_bytes.push_back(req.length_type[7:0]);

    foreach(req.payload[i])
      frame_bytes.push_back(req.payload[i]);


    //-------------------------------------------------
    // CRC Calculation
    //-------------------------------------------------
    crc_val = eth_crc32(frame_bytes);

    // ⭐ Error Injection

if (!crc_valid) begin
  crc_val ^= 32'h0000_0001;  // toggle bit 0 of the 32-bit CRC
end

    req.crc.delete();
    req.crc.push_back(crc_val[31:24]);
    req.crc.push_back(crc_val[23:16]);
    req.crc.push_back(crc_val[15:8]);
    req.crc.push_back(crc_val[7:0]);
    


    finish_item(req);

  endtask

endclass
