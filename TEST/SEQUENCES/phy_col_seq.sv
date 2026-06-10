class phy_col_seq extends uvm_sequence;

  // ------------------------------------------------
  // Original knobs (Preserved)
  // ------------------------------------------------
  rand bit col;
  rand bit late_col;

  // ------------------------------------------------
  // Retry / Stress Controls
  // ------------------------------------------------
  rand int unsigned col_cnt;
  rand bit force_retry_limit;

  // ------------------------------------------------
  // Constraints
  // ------------------------------------------------
  constraint col_dist {
    col      dist {0 := 80, 1 := 20};
    late_col dist {0 := 95, 1 := 5};

    if (late_col)
      col == 0;
  }

  constraint col_cnt_c {

    // Normal retry behaviour
    col_cnt inside {[1:8]};

    // Retry limit stress
    if(force_retry_limit)
      col_cnt inside {[16:20]};
  }

  `uvm_object_utils(phy_col_seq)
  `uvm_declare_p_sequencer(eth_tx_phy_sequencer)

  //-------------------------------------------------
  function new(string name="phy_col_seq");
    super.new(name);
  endfunction

  //-------------------------------------------------
  virtual task body();
    // Default Idle
    p_sequencer.vif.col = 1'b0;
    p_sequencer.vif.crs = 1'b0;

    //-------------------------------------------------
    // Wait for TX Start
    //-------------------------------------------------
    @(posedge p_sequencer.vif.tx_en);

    //-------------------------------------------------
    // NORMAL COLLISION (Retry Based)
    //-------------------------------------------------
   if(col) begin

      `uvm_info(get_name(),
        $sformatf("Starting PHY Collision Seq. Count=%0d", col_cnt),
        UVM_LOW)
  // Early collision window
        repeat($urandom_range(10,40))
          @(posedge p_sequencer.vif.clk);
        repeat(col_cnt) begin
        // Assert CRS + COL together
        p_sequencer.vif.col <= 1'b1;
        repeat($urandom_range(400,600))
        @(posedge p_sequencer.vif.clk);
        // Clear collision
        p_sequencer.vif.col <= 1'b0;
      end
    end

    //-------------------------------------------------
    // LATE COLLISION
    //-------------------------------------------------
    if(late_col) begin

      `uvm_info(get_name(),"Starting Late Collision Seq",UVM_LOW)

      // Late collision timing (after slot window)
      repeat($urandom_range(60,120))
        @(posedge p_sequencer.vif.clk);

      p_sequencer.vif.crs <= 1'b1;
      p_sequencer.vif.col <= 1'b1;

      @(posedge p_sequencer.vif.clk);

      p_sequencer.vif.col <= 1'b0;
      p_sequencer.vif.crs <= 1'b0;
    end

    //-------------------------------------------------
    // Wait for TX End
    //-------------------------------------------------
    //@(negedge p_sequencer.vif.tx_en);

    `uvm_info(get_name(),"Finished PHY Collision Seq",UVM_LOW)

  endtask

endclass

