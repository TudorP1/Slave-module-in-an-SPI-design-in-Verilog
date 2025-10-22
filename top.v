`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/31/2025 10:33:19 AM
// Design Name: 
// Module Name: top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module top(
    input sclk, sw1, CLK100MHZ, MOSI, // intr?ri: ceas SPI, buton reset, ceas principal 100 MHz, date MOSI
    input wire CS,                     // semnal Chip Select (activ pe 0)
    output wire [6:0] seg,             // ie?ire pentru segmente display 7-segmente
    output [3:0] an,                   // anoduri pentru multiplexarea cifrelor 7-segmente
    output  MISO,                      // linia SPI Master In Slave Out
    output [3:0] JA,                   // header PMOD (export semnale SPI)
    output LED0,LED1,LED2,LED3,LED4,LED5,LED6,LED7,LED8 // LED-uri pentru debugging
    );

    // fire interne pentru interconectarea modulelor
    wire [3:0] cntr;     
    wire RW, ok, citire;
    wire [4:0] rgfile;
    wire [4:0] val_bun;
    wire [3:0] in1, in2;
    wire puls;
    wire transmitere;
   
    // mapare semnale pe LED-uri pentru debugging
    assign LED8 = MISO;           // arat? ie?irea MISO pe LED8
    assign LED2 = val_bun[0];
    assign LED3 = val_bun[1];
    assign LED4 = val_bun[2];
    assign LED5 = val_bun[3];
    assign LED6 = val_bun[4];
    assign JA[0] = mosi_w;        // export? MOSI pe header JA
    assign JA[1] = miso_w;        // export? MISO pe header JA
    assign JA[2] = cs_w;          // export? CS pe header JA
    assign JA[3] = sclk_w;        // export? SCLK pe header JA
    assign LED0 = ok;             // semnal de validare
    assign LED1 = CS;             // starea semnalului CS

    // mapare semnale SPI c?tre fire interne
    assign mosi_w = MOSI;
    assign MISO   = miso_w;
    assign cs_w   = CS;
    assign sclk_w = sclk;

    // fire interne pentru semnale SPI
    wire sclk_w, cs_w, miso_w, mosi_w;
    
    // sincronizare reset cu ceasul de 100 MHz
    wire rst_sync;
    rst_syncron cct(
        .reset_n(sw1),       
        .clk(CLK100MHZ),     
        .reset_n_sync(rst_sync) 
    );
    
    // instan?iere modul Slave SPI
    Slave_SPI s1(
        .rst(rst_sync),
        .transmitere(transmitere),
        .citire(citire),
        .MOSI(mosi_w),
        .sclk(sclk_w),
        .CS(cs_w),
        .MISO(miso_w),
        .data(rgfile),
        .in1(in1),
        .in2(in2),
        .ok(ok),
        .cntr_copy(cntr),
        .CLK100MHZ(CLK100MHZ),
        .puls(puls)
    );    
    // instan?iere modul pentru display LCD 7-segmente
    LCD l1(
        .clk(CLK100MHZ),
        .ok(ok),
        .rst(rst_sync),
        .in1(in1),
        .in2(in2),
        .CS(CS),
        .seg(seg),     
        .cntr(cntr),
        .an(an),       
        .puls(puls)
    );    
    // instan?iere modul register file
    register_file r1(
        .transmitere(transmitere),
        .puls(puls),
        .citire(citire),
        .rgfile(rgfile),
        .cntr(cntr),
        .rst(rst_sync),  
        .CS(CS),
        .CLK100MHZ(CLK100MHZ),
        .ok(ok),
        .val_bun(val_bun) 
    );
    
endmodule
