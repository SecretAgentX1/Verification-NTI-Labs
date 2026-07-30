module ALU_tb;

  logic [15:0] A, B;
  logic [ 3:0] ALU_FUN;
  bit          CLK;
  logic        Arith_Flag;
  logic        Carry_Flag;
  logic        Logic_Flag;
  logic        CMP_Flag;
  logic        Shift_Flag;
  logic [15:0] ALU_OUT;


  typedef struct packed {
    shortint unsigned A;
    shortint unsigned B;
    bit [3:0] ALU_FUN;
  } In;

  typedef struct packed {
    bit        Arith_Flag;
    bit        Carry_Flag;
    bit        Logic_Flag;
    bit        CMP_Flag;
    bit        Shift_Flag;
    bit [15:0] ALU_OUT;
  } Out;

  In  Driving[$];
  In  MonIn  [$];
  Out MonOut [$];
  Out predict[$];
  ALU_16B DUT (
      .A(A),
      .B(B),
      .ALU_FUN(ALU_FUN),
      .CLK(CLK),
      .Arith_Flag(Arith_Flag),
      .Carry_Flag(Carry_Flag),
      .Logic_Flag(Logic_Flag),
      .CMP_Flag(CMP_Flag),
      .Shift_Flag(Shift_Flag),
      .ALU_OUT(ALU_OUT)
  );
  always #5 CLK = ~CLK;
  task generator();
    repeat (100) begin
      In gen;
      gen.A = $urandom();
      gen.B = $urandom();
      gen.ALU_FUN = $urandom_range(0, 15);

      Driving.push_back(gen);
    end
  endtask : generator


  task driver();
    forever begin
      @(negedge CLK) begin
        if (Driving.size() != 0) begin

          {A, B, ALU_FUN} = Driving.pop_front();
          $display("Driving A with %d", A);
          $display("Driving B with %d", B);
          $display("Driving ALU_FUN with %d", ALU_FUN);
        end else break;
      end
    end
  endtask : driver


  task mon_in();
    automatic int counter = 0;
    forever begin
      In monin;
      @(posedge CLK);
      #1;
      monin.A <= A;
      monin.B <= B;
      monin.ALU_FUN <= ALU_FUN;
      #1;
      MonIn.push_back(monin);
      counter++;
      if (counter == 99) break;
    end
  endtask : mon_in

  task mon_out();
    automatic int counter = 0;
    forever begin

      Out monout;
      @(posedge CLK);
      #1;
      monout.ALU_OUT <= ALU_OUT;
      monout.Arith_Flag <= Arith_Flag;
      monout.Carry_Flag <= Carry_Flag;
      monout.Logic_Flag <= Logic_Flag;
      monout.CMP_Flag <= CMP_Flag;
      monout.Shift_Flag <= Shift_Flag;
      #1;
      MonOut.push_back(monout);
      counter++;
      if (counter == 99) break;
    end
  endtask : mon_out


  task predictor();
    forever begin
      Out pre;
      In  preIn;
      @(posedge CLK);
      #3;

      pre = '0;

      if (MonIn.size() != 0) begin
        preIn = MonIn.pop_front();

        case (preIn.ALU_FUN)
          4'b0000: begin
            {pre.Carry_Flag, pre.ALU_OUT} = preIn.A + preIn.B;
            pre.Arith_Flag = 1'b1;
          end

          4'b0001: begin
            {pre.Carry_Flag, pre.ALU_OUT} = preIn.A - preIn.B;
            pre.Arith_Flag = 1'b1;
          end

          4'b0010: begin
            pre.ALU_OUT    = preIn.A * preIn.B;
            pre.Arith_Flag = 1'b1;
          end

          4'b0011: begin
            pre.ALU_OUT    = preIn.A / preIn.B;
            pre.Arith_Flag = 1'b1;
          end

          4'b0100: begin
            pre.ALU_OUT    = preIn.A & preIn.B;
            pre.Logic_Flag = 1'b1;
          end

          4'b0101: begin
            pre.ALU_OUT    = preIn.A | preIn.B;
            pre.Logic_Flag = 1'b1;
          end

          4'b0110: begin
            pre.ALU_OUT    = ~(preIn.A & preIn.B);
            pre.Logic_Flag = 1'b1;
          end

          4'b0111: begin
            pre.ALU_OUT    = ~(preIn.A | preIn.B);
            pre.Logic_Flag = 1'b1;
          end

          4'b1000: begin
            pre.ALU_OUT    = preIn.A ^ preIn.B;
            pre.Logic_Flag = 1'b1;
          end

          4'b1001: begin
            pre.ALU_OUT    = ~(preIn.A ^ preIn.B);
            pre.Logic_Flag = 1'b1;
          end

          4'b1010: begin
            pre.CMP_Flag = 1'b1;
            if (preIn.A == preIn.B) pre.ALU_OUT = 16'b1;
            else pre.ALU_OUT = 16'b0;
          end

          4'b1011: begin
            pre.CMP_Flag = 1'b1;
            if (preIn.A > preIn.B) pre.ALU_OUT = 16'b10;
            else pre.ALU_OUT = 16'b0;
          end

          4'b1100: begin
            pre.CMP_Flag = 1'b1;
            if (preIn.A < preIn.B) pre.ALU_OUT = 16'b11;
            else pre.ALU_OUT = 16'b0;
          end

          4'b1101: begin
            pre.Shift_Flag = 1'b1;
            pre.ALU_OUT    = preIn.A >> 1;
          end

          4'b1110: begin
            pre.Shift_Flag = 1'b1;
            pre.ALU_OUT    = preIn.A << 1;
          end

          default: begin
            pre.Arith_Flag = 1'b0;
            pre.Logic_Flag = 1'b0;
            pre.CMP_Flag   = 1'b0;
            pre.Shift_Flag = 1'b0;
            pre.ALU_OUT    = 16'b0;
          end
        endcase

        predict.push_back(pre);
      end else break;
    end
  endtask : predictor

  task check();
    automatic int counter = 0;
    forever begin
      Out checkPredict;
      Out checkOut;
      @(posedge CLK);
      #4;
      if (MonOut.size() != 0) begin
        checkOut = MonOut.pop_front();
        checkPredict = predict.pop_front();
        $display(
            "Predicted: ALU_OUT=%0d Arith=%0b Carry=%0b Logic=%0b CMP=%0b Shift=%0b | Actual: ALU_OUT=%0d Arith=%0b Carry=%0b Logic=%0b CMP=%0b Shift=%0b",
            checkPredict.ALU_OUT, checkPredict.Arith_Flag, checkPredict.Carry_Flag,
            checkPredict.Logic_Flag, checkPredict.CMP_Flag, checkPredict.Shift_Flag,
            checkOut.ALU_OUT, checkOut.Arith_Flag, checkOut.Carry_Flag, checkOut.Logic_Flag,
            checkOut.CMP_Flag, checkOut.Shift_Flag);
        if (checkOut.ALU_OUT      == checkPredict.ALU_OUT      &&
        checkOut.Arith_Flag   == checkPredict.Arith_Flag   &&
        checkOut.Carry_Flag   == checkPredict.Carry_Flag   &&
        checkOut.Logic_Flag   == checkPredict.Logic_Flag   &&
        checkOut.CMP_Flag     == checkPredict.CMP_Flag     &&
        checkOut.Shift_Flag   == checkPredict.Shift_Flag) begin
          $display("%d test: passed ", counter);
          counter++;
        end else begin
          $display("%d test: failed", counter);
          counter++;
        end
      end else break;
    end
  endtask : check


  initial begin
    CLK = 1;
    fork

      generator();
      driver();
      mon_in();
      mon_out();
      predictor();
      check();
    join
    #20 $finish;
  end

endmodule : ALU_tb
