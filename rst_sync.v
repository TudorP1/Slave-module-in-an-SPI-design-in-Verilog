`timescale 1ns / 1ps

//////////////////////////////////////////////////////////////////////////////////

// Company: 

// Engineer: 

// 

// Create Date: 08/06/2025 01:03:30 PM

// Design Name: 

// Module Name: rst_syncron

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
 
 
module rst_syncron(

input wire reset_n,

    input wire clk,

    output reg reset_n_sync

    );

    reg reset_n_del;

    reg cnt_clock;
 
    always @(posedge clk ) begin


                reset_n_del <= reset_n;

                reset_n_sync <= reset_n_del;         

    end

endmodule

 