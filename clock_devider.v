`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/05/2025 09:31:16 AM
// Design Name: 
// Module Name: clock_divider_10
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


module clock_devider (
    input wire clk,         // Input clock signal
    input wire rst,         // Synchronous reset (active high)
    output reg clk_out      // Divided clock output with 50% duty cycle
);

    reg [3:0] counter;      // 4-bit counter to divide by 10

    // 50% Duty Cycle Clock Divider with division factor of 10
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= 0;   // Reset the counter
            clk_out <= 0;   // Reset the output clock
        end else begin
            // Increment the counter on each clock cycle
            if (counter < 9) begin
                counter <= counter + 1;
            end else begin
                counter <= 0;    // Reset the counter after reaching 10
            end

            // Toggle clk_out every 5 cycles to achieve 50% duty cycle
            if (counter < 5) begin
                clk_out <= 1;    // High for the first 5 clock cycles
            end else begin
                clk_out <= 0;    // Low for the next 5 clock cycles
            end
        end
    end

endmodule
