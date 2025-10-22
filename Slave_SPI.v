`timescale 1ns / 1ps  // unitatea de timp este 1ns, precizia de simulare 1ps

//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/31/2025 10:33:48 AM
// Design Name: 
// Module Name: Slave_SPI
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Modul de tip Slave pentru protocolul SPI
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module Slave_SPI(
    input sclk, CS, MOSI, ok, puls, rst, CLK100MHZ, // intr?ri: semnale SPI ?i de control
    output reg MISO,                                // ie?ire SPI c?tre Master
    output reg [4:0] data,                          // registru cu adresa
    output reg [3:0] in1,                           // date 
    output reg [3:0] in2,                           // date 
    output reg citire, transmitere,                 // semnale de control pentru registre slave
    output reg [3:0] cntr_copy                      // contor
);

    // registre interne
    reg RW;                     // semnal citire/scriere
    reg [1:0] error;             // semnal eroare pentru MISO
    reg [5:0] j;                // contor pentru transmisie pe MISO
    reg [7:0] trimis = 8'b10101010;     // model de date bune pentru receptie buna de la master
    reg [7:0] trimis_rau = 8'b11111111; // model de date pentru transmisie eronata de la master
    reg [7:0] test = 8'b00000000;       // model de RW=0
    reg [1:0] state_MISO;       // stare transmisie MISO


// Bloc pentru generare MISO

always @(posedge sclk, posedge CS) begin
    if (CS==1) begin // dac? slave-ul nu e selectat (CS=1)
        MISO <= 0;   // linia MISO e pus? în 0
        j <= 0;      // reset?m contorul j
        error[0] <= ok;   // salv?m semnalul ok
        error[1] <= puls; // salv?m semnalul puls
        state_MISO <= 0; // reset?m FSM
    end
    else begin // dac? CS=0, slave-ul este activ
        if (j<2) begin
            // primele 2 bi?i trimit semnalele dani[]
            MISO <= error[j];
            j <= j+1;
        end
        else if (j>=2 && j<8) begin
            // apoi trimite 0-uri pentru padding
            MISO <= 0;
            j <= j+1;
        end
        else if (j>=8 && j<15) begin
            // transmisie efectiv? de date
            if (RW==1) begin // doar dac? e scriere
                if (ok==0 && puls==0) begin
                    // dac? condi?iile sunt bune, trimitem pattern-ul corect
                    MISO <= trimis[j-8];
                    j <= j+1;
                end
                else begin
                    // altfel trimitem pattern-ul eronat
                    MISO <= trimis_rau[j-8];
                    j <= j+1;
                end
            end
            else begin
                // dac? RW=0, trimitem doar 0-uri
                MISO <= test[j-8];
                j <= j+1;
            end
        end
        else begin
            // dup? terminarea celor 8 bi?i
            if (RW==1) begin
                if (ok==0 && puls==0)
                    MISO <= trimis[7];     // repet? ultimul bit bun
                else
                    MISO <= trimis_rau[7]; // repet? ultimul bit r?u
            end
            else begin
                MISO <= test[7];           // repet? ultimul bit din test
            end
        end
    end
end


// Bloc pentru recep?ia datelor (MOSI)
reg [3:0] cntr; // contor pe 4 bi?i pentru pozi?ia bitului SPI

always @(negedge sclk, posedge CS) begin
    if (CS) begin // dac? slave-ul e dezactivat
        transmitere <= 1;
        cntr <= 15;   // ini?ializ?m contorul la 15
        in1 <= 0;
        in2 <= 0;
        data <= 0;
        citire <= 0;
    end
    else begin // dac? slave-ul e activ (CS=0)
        if (cntr > 0) begin
            cntr_copy <= cntr;     // copiem valoarea contorului
            cntr <= cntr - 1;      // sc?dem contorul la fiecare front descendent
            transmitere <= 0;      // transmitere inactiv
        end   

        if (cntr == 0) begin
            // ultimul bit primit se pune în in1[0]
            in1[0] <= MOSI;
            transmitere <= 1; // marc?m final de transmisie
        end

        if (cntr >= 11) begin
            // salv?m 5 bi?i în registrul data[]
            data[cntr-11] <= MOSI;
        end

        if (cntr == 10) begin
            // bitul 10 reprezint? semnalul RW
            RW <= MOSI;
            citire <= 1;
        end
        else begin
            citire <= 0;
        end    

        if (cntr > 3 && cntr < 8) begin
            // înc?rc?m bi?i în registrul in2[]
            in2[cntr-4] <= MOSI;               
        end

        if (cntr > 0 && cntr <= 3) begin
            // înc?rc?m bi?i în registrul in1[]
            in1[cntr] <= MOSI;                    
        end                
    end
end

endmodule
