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

module DAC_F_E(
  input        clk,
  input        rst,
  input  [5:0] btn,
  input        add_sel,
  output reg   dac_csn,
  output reg   dac_ldacn,
  output reg   dac_wrn,
  output reg   dac_a_b,
  output reg [7:0] dac_d,
  output reg [7:0] led_out,
  output reg [7:0] LCD_D,
  output reg       LCD_RS,
  output reg       LCD_RW,
  output reg       LCD_E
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

  reg [23:0] slow;
  always @(posedge clk or negedge rst) begin
    if(!rst) slow <= 24'd0;
    else slow <= slow + 1'b1;
  end

  function [7:0] hex_ascii;
    input [3:0] v;
    begin
      case(v)
        4'h0: hex_ascii=8'h30; 4'h1: hex_ascii=8'h31; 4'h2: hex_ascii=8'h32; 4'h3: hex_ascii=8'h33;
        4'h4: hex_ascii=8'h34; 4'h5: hex_ascii=8'h35; 4'h6: hex_ascii=8'h36; 4'h7: hex_ascii=8'h37;
        4'h8: hex_ascii=8'h38; 4'h9: hex_ascii=8'h39; 4'hA: hex_ascii=8'h41; 4'hB: hex_ascii=8'h42;
        4'hC: hex_ascii=8'h43; 4'hD: hex_ascii=8'h44; 4'hE: hex_ascii=8'h45; 4'hF: hex_ascii=8'h46;
      endcase
    end
  endfunction

  reg [7:0] txt0;
  reg [7:0] txt1;
  reg [7:0] txt2;
  reg [7:0] txt3;
  reg [7:0] txt4;
  reg [7:0] txt5;
  reg [7:0] txt6;
  reg [7:0] txt7;
  reg [7:0] txt8;
  reg [7:0] txt9;
  reg [7:0] txt10;
  reg [7:0] txt11;
  reg [7:0] txt12;
  reg [7:0] txt13;
  reg [7:0] txt14;
  reg [7:0] txt15;

  reg [7:0] line1 [0:15];
  reg [7:0] line2 [0:15];

  always @(*) begin
    txt0  = 8'h44;
    txt1  = 8'h41;
    txt2  = 8'h43;
    txt3  = 8'h3A;
    txt4  = 8'h20;
    txt5  = hex_ascii(dac_d_temp[7:4]);
    txt6  = hex_ascii(dac_d_temp[3:0]);
    txt7  = 8'h20;
    txt8  = 8'h20;
    txt9  = 8'h20;
    txt10 = 8'h20;
    txt11 = 8'h20;
    txt12 = 8'h20;
    txt13 = 8'h20;
    txt14 = 8'h20;
    txt15 = 8'h20;
  end

  integer i;
  always @(*) begin
    line1[0]=txt0;  line1[1]=txt1;  line1[2]=txt2;  line1[3]=txt3;
    line1[4]=txt4;  line1[5]=txt5;  line1[6]=txt6;  line1[7]=txt7;
    line1[8]=txt8;  line1[9]=txt9;  line1[10]=txt10; line1[11]=txt11;
    line1[12]=txt12; line1[13]=txt13; line1[14]=txt14; line1[15]=txt15;

    line2[0]=8'h43;
    line2[1]=8'h48;
    line2[2]=8'h3A;
    line2[3]=8'h20;
    line2[4]= add_sel ? 8'h42 : 8'h41;
    line2[5]=8'h20;
    line2[6]=8'h20;
    line2[7]=8'h20;
    line2[8]=8'h20;
    line2[9]=8'h20;
    line2[10]=8'h20;
    line2[11]=8'h20;
    line2[12]=8'h20;
    line2[13]=8'h20;
    line2[14]=8'h20;
    line2[15]=8'h20;
  end

  reg [7:0] laddr;
  reg [5:0] pos;
  reg [3:0] lcd_state;
  reg [19:0] tcnt;

  always @(posedge clk or negedge rst) begin
    if(!rst) begin
      LCD_RS <= 1'b0;
      LCD_RW <= 1'b0;
      LCD_E  <= 1'b0;
      LCD_D  <= 8'h00;
      lcd_state <= 4'd0;
      tcnt <= 20'd0;
      pos <= 6'd0;
      laddr <= 8'h80;
    end else begin
      case(lcd_state)
        4'd0: begin
          if(tcnt==20'd3_00000) begin
            LCD_RS<=1'b0; LCD_RW<=1'b0; LCD_D<=8'h38; LCD_E<=1'b1; lcd_state<=4'd1; tcnt<=0;
          end else tcnt<=tcnt+1'b1;
        end
        4'd1: begin
          if(tcnt==20'd2000) begin
            LCD_E<=1'b0; lcd_state<=4'd2; tcnt<=0;
          end else tcnt<=tcnt+1'b1;
        end
        4'd2: begin
          if(tcnt==20'd3_00000) begin
            LCD_RS<=1'b0; LCD_RW<=1'b0; LCD_D<=8'h0C; LCD_E<=1'b1; lcd_state<=4'd3; tcnt<=0;
          end else tcnt<=tcnt+1'b1;
        end
        4'd3: begin
          if(tcnt==20'd2000) begin
            LCD_E<=1'b0; lcd_state<=4'd4; tcnt<=0;
          end else tcnt<=tcnt+1'b1;
        end
        4'd4: begin
          if(tcnt==20'd3_00000) begin
            LCD_RS<=1'b0; LCD_RW<=1'b0; LCD_D<=8'h06; LCD_E<=1'b1; lcd_state<=4'd5; tcnt<=0;
          end else tcnt<=tcnt+1'b1;
        end
        4'd5: begin
          if(tcnt==20'd2000) begin
            LCD_E<=1'b0; lcd_state<=4'd6; tcnt<=0;
          end else tcnt<=tcnt+1'b1;
        end
        4'd6: begin
          if(tcnt==20'd3_00000) begin
            LCD_RS<=1'b0; LCD_RW<=1'b0; LCD_D<=8'h01; LCD_E<=1'b1; lcd_state<=4'd7; tcnt<=0;
          end else tcnt<=tcnt+1'b1;
        end
        4'd7: begin
          if(tcnt==20'd6_00000) begin
            LCD_E<=1'b0; lcd_state<=4'd8; tcnt<=0; pos<=0; laddr<=8'h80;
          end else tcnt<=tcnt+1'b1;
        end
        4'd8: begin
          if(tcnt==20'd30000) begin
            LCD_RS<=1'b0; LCD_RW<=1'b0; LCD_D<=laddr; LCD_E<=1'b1; lcd_state<=4'd9; tcnt<=0;
          end else tcnt<=tcnt+1'b1;
        end
        4'd9: begin
          if(tcnt==20'd2000) begin
            LCD_E<=1'b0; lcd_state<=4'd10; tcnt<=0;
          end else tcnt<=tcnt+1'b1;
        end
        4'd10: begin
          if(tcnt==20'd30000) begin
            LCD_RS<=1'b1; LCD_RW<=1'b0;
            case(laddr)
              8'h80: LCD_D<=line1[pos];
              8'hC0: LCD_D<=line2[pos-6'd16];
              default: LCD_D<=8'h20;
            endcase
            LCD_E<=1'b1; lcd_state<=4'd11; tcnt<=0;
          end else tcnt<=tcnt+1'b1;
        end
        4'd11: begin
          if(tcnt==20'd2000) begin
            LCD_E<=1'b0; tcnt<=0;
            pos<=pos+1'b1;
            if(laddr==8'h80 && pos==6'd15) begin
              laddr<=8'hC0;
            end else if(laddr==8'hC0 && pos==6'd31) begin
              lcd_state<=4'd8; laddr<=8'h80; pos<=0;
            end else begin
              lcd_state<=4'd10;
            end
          end else tcnt<=tcnt+1'b1;
        end
        default: lcd_state<=4'd0;
      endcase
    end
  end

endmodule

