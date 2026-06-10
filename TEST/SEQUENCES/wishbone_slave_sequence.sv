`ifndef WB_SLAVE_SEQUENCE_SV
`define WB_SLAVE_SEQUENCE_SV

class wb_slave_sequence extends uvm_sequence #(eth_wb_seq_item);

  `uvm_object_utils(wb_slave_sequence)
  `uvm_declare_p_sequencer(eth_wb_slave_sequencer)

  eth_wb_seq_item req;
  eth_wb_seq_item rsp,rsp_temp;
	local int counter;
	rand int byte_cnt;// give the byte count for which you want delayed ack
	rand int delay_cnt;// give the cycle count for how many cycle you want delay

	constraint byte_cnt_constraint {
    soft byte_cnt == 0;
	}

	constraint delay_cnt_constraint {
    soft delay_cnt == 0;
	}


  function new(string name="wb_slave_sequence");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_info(get_type_name(), "Reactive slave sequence started", UVM_LOW)

    forever begin
      // ------------------------------------------------------------
      // 1. Get request from slave monitor (via sequencer FIFO)
      // ------------------------------------------------------------
      p_sequencer.request_fifo.get(req);

      `uvm_info(get_type_name(),$sformatf("Received request: addr=0x%08x we=%0d data=0x%08x",req.addr, req.we, req.data_q[0]),UVM_MEDIUM)

      // ------------------------------------------------------------
      // 2. Create response
      // ------------------------------------------------------------
      rsp = eth_wb_seq_item::type_id::create("rsp");
      rsp.copy(req);

      // ------------------------------------------------------------
      // 4. READ / WRITE handling
      // ------------------------------------------------------------
      if (req.we) begin
        // ---------------- WRITE ----------------
//         `uvm_do_with(req, { req.data == $urandom; })   // for 8-bit
        p_sequencer.wb_storage.write_word(req.addr, req.data_q[0]);

        `uvm_info(get_type_name(),$sformatf("WRITE: addr=0x%08x data=0x%08x",req.addr, req.data_q.pop_front()),UVM_MEDIUM)
        counter++;

			if(counter == byte_cnt)begin
			  rsp_temp = eth_wb_seq_item::type_id::create("rsp_temp");
				rsp_temp.randomize() with {ack_delay == delay_cnt;};
				rsp_temp.copy(rsp);
      `uvm_send(rsp_temp)
			end
			else
      `uvm_send(rsp)
      end else begin
        // ---------------- READ -----------------
        rsp.data_q.push_back(p_sequencer.wb_storage.read_word(req.addr));
        counter++;
        `uvm_info(get_type_name(),$sformatf("READ: addr=0x%08x data=0x%08x",req.addr, rsp.data_q[0]),UVM_MEDIUM)
      end

      // ------------------------------------------------------------
      // 5. Send response to slave driver
      // ------------------------------------------------------------
			if(counter == byte_cnt)begin
			  rsp_temp = eth_wb_seq_item::type_id::create("rsp_temp");
				rsp_temp.randomize() with {ack_delay == delay_cnt;};
				rsp_temp.copy(rsp);
      `uvm_send(rsp_temp)
			end
			else
      `uvm_send(rsp)
    end
  endtask

endclass

`endif
