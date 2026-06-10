class ral_bit_bash_test extends ethernet_mac_base_test;
  `uvm_component_utils(ral_bit_bash_test)
  
  uvm_reg_bit_bash_seq seq;
  wb_slave_sequence wb_slave_seq;

  function new(string name = "ral_bit_bash_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
  endfunction
  
  task run_phase(uvm_phase phase);
    seq = uvm_reg_bit_bash_seq::type_id::create("seq");
    seq.model=env_h.reg_blk_h;

    $display("starting the ral sequence");
    wb_slave_seq = wb_slave_sequence::type_id::create("wb_slave_seq");
    phase.raise_objection(this);
     fork
    wb_slave_seq.start(env_h.v_seqr_h.wb_slv_seqr_h);
        join_none
    seq.start(null);
		$display($time,"ok");
    phase.phase_done.set_drain_time(this, 50000);
    phase.drop_objection(this);

  endtask
endclass
