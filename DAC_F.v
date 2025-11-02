`timescale 1ns / 1ps

module oneshot_universal #(parameter WIDTH=1)(
  input  clk,
  input  rst,
  input  [WIDTH-1:0] din,
  output reg [WIDTH-1:0] dout
);
  reg [WIDTH-1:0] s0;
  reg [WIDTH-1:0] s1;
  reg [WIDTH-1:0] prev;
  always @(posedge clk or negedge rst) begin
    if(!rst) begin
      s0   <= {WIDTH{1'b0}};
      s1   <= {WIDTH{1'b0}};
      prev <= {WIDTH{1'b0}};
      dout <= {WIDTH{1'b0}};
    end else begin
      s0   <= din;
      s1   <= s0;
      dout <= s1 & ~prev;
      prev <= s1;
    end
  end
endmodule

module DAC_F(
  input        clk,
  input        rst,
  input  [5:0] btn,
  input        add_sel,
  output reg   dac_csn,
  output reg   dac_ldacn,
  output reg   dac_wrn,
  output reg   dac_a_b,
  output reg [7:0] dac_d,
  output reg [7:0] led_out
);

  reg  [7:0] dac_d_temp;
  reg  [7:0] cnt;
  wire [5:0] btn_t;
  reg  [1:0] state;

  parameter DELAY   = 2'b00;
  parameter SET_WRN = 2'b01;
  parameter UP_DATA = 2'b10;

  oneshot_universal #(.WIDTH(6)) O1(
    .clk(clk),
    .rst(rst),
    .din(btn),
    .dout(btn_t)
  );

  always @(posedge clk or negedge rst) begin
    if(!rst) state <= DELAY;
    else begin
      case(state)
        DELAY   : if(cnt==8'd200) state <= SET_WRN;
        SET_WRN : if(cnt==8'd50 ) state <= UP_DATA;
        UP_DATA : if(cnt==8'd30 ) state <= DELAY;
      endcase
    end
  end

  always @(posedge clk or negedge rst) begin
    if(!rst) cnt <= 8'd0;
    else begin
      case(state)
        DELAY   : cnt <= (cnt>=8'd200)? 8'd0 : cnt+1'b1;
        SET_WRN : cnt <= (cnt>=8'd50 )? 8'd0 : cnt+1'b1;
        UP_DATA : cnt <= (cnt>=8'd30 )? 8'd0 : cnt+1'b1;
      endcase
    end
  end

  always @(posedge clk or negedge rst) begin
    if(!rst) dac_wrn <= 1'b1;
    else begin
      case(state)
        DELAY   : dac_wrn <= 1'b1;
        SET_WRN : dac_wrn <= 1'b0;
        UP_DATA : dac_d   <= dac_d_temp;
      endcase
    end
  end

  always @(posedge clk or negedge rst) begin
    if(!rst) begin
      dac_d_temp <= 8'd0;
      led_out    <= 8'd0;
    end else begin
      if     (btn_t==6'b100000) dac_d_temp <= dac_d_temp - 8'd1;
      else if(btn_t==6'b010000) dac_d_temp <= dac_d_temp + 8'd1;
      else if(btn_t==6'b001000) dac_d_temp <= dac_d_temp - 8'd2;
      else if(btn_t==6'b000100) dac_d_temp <= dac_d_temp + 8'd2;
      else if(btn_t==6'b000010) dac_d_temp <= dac_d_temp - 8'd8;
      else if(btn_t==6'b000001) dac_d_temp <= dac_d_temp + 8'd8;
      led_out <= dac_d_temp;
    end
  end

  always @(posedge clk) begin
    dac_csn   <= 1'b0;
    dac_ldacn <= 1'b0;
    dac_a_b   <= add_sel;
  end

endmodule

