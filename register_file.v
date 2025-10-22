`timescale 1ns / 1ps   // unitatea de timp: 1ns, precizia de simulare: 1ps

//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 07/31/2025 02:09:06 PM
// Design Name: 
// Module Name: register_file
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: Modul care gestioneaz? validarea datelor primite prin SPI
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module register_file(
        input [4:0] rgfile,          // date primite din Slave_SPI
        input [3:0] cntr,            // contor pentru pozi?ia bi?ilor
        input citire, transmitere,   // semnale de control
        input CLK100MHZ, CS, rst, RW,// ceas principal, chip select, reset, citire/scriere
        output reg ok, puls,         // semnale de validare pentru date
        output reg [4:0] val_bun     // date validate (copie din rgfile)
    );
        
    // registre interne pentru sincronizare
    reg CS_sync_1, CS_sync_2;             // sincronizare CS pe ceasul de 100 MHz
    reg citire_sync_1, citire_sync_2;     // sincronizare semnal citire
    reg t_sync_1, t_sync_2;               // sincronizare transmitere
    reg [3:0] cntr_bun;                   // copie stabilizat? a contorului
    reg [1:0] state;                      // stare FSM

    // definim st?rile FSM
    localparam S_IDLE = 2'd0,  // stare ini?ial?
               S_SEND = 2'd1,  // stare de transmitere
               S_WAIT = 2'd2;  // stare de a?teptare

 
    // Sincronizare semnale externe
 
    always @ (posedge CLK100MHZ) begin
        if (rst==0) begin
            t_sync_1 <= 0;
            t_sync_2 <= 0;
            CS_sync_1 <= 0;
            CS_sync_2 <= 0;
            citire_sync_1 <= 0;
            citire_sync_2 <= 0;
        end
        else begin
            CS_sync_1 <= CS;                 // sincronizare CS
            CS_sync_2 <= CS_sync_1;
            
            citire_sync_1 <= citire;         // sincronizare citire
            citire_sync_2 <= citire_sync_1;
            
            t_sync_1 <= transmitere;         // sincronizare transmitere
            t_sync_2 <= t_sync_1;
        end
    end
    
    // Salvare copie a contorului
    always @ (posedge CLK100MHZ) begin
        if (rst==0) begin
            cntr_bun <= 0;
        end
        else begin
            if (transmitere==1) begin
                cntr_bun <= cntr; // salveaz? contorul doar când transmitere=1
            end
        end
    end
  
    // Validare date primite
    always @ (posedge CLK100MHZ) begin
        if (rst==0) begin
            val_bun <= 0;
        end
        if (citire_sync_2 == 1) begin
            val_bun <= rgfile; // când semnalul de citire e activ ? salveaz? datele primite
        end 
    end
  
    // FSM pentru generare puls ?i ok
    always @ (posedge CLK100MHZ) begin
        if (rst==0) begin
            puls <= 1;   // ini?ial puls=1
            ok <= 1;     // ini?ial ok=1
            state <= 0;  // FSM în starea IDLE
        end
        else begin
            case (state)
            
                S_IDLE: begin
                    // a?teapt? CS s? devin? 1 (ne-selectat)
                    if (CS_sync_2 == 1) begin
                        state <= S_SEND;
                    end
                end
          
                S_SEND: begin
                    if (CS_sync_2 == 0) begin
                        // dac? CS coboar? la 0, trecem în starea WAIT
                        state <= S_WAIT;
                    end   
                    else begin
                        // gener?m semnalul puls în func?ie de contor
                        case (cntr_bun)
                            4'b0000: puls <= 0;
                            4'b1111: puls <= 0;
                            default: puls <= 1;
                        endcase
                         
                        // valid?m datele în func?ie de valoarea lor
                        case (val_bun)
                            5'b01010: ok <= 0; // dac? datele sunt "01010", semnal?m eroare (ok=0)
                            default: ok <= 1;  // altfel ok=1
                        endcase
                    end
                end
          
                S_WAIT: begin
                    // revenim în IDLE când CS revine la 1
                    if (CS_sync_2 == 1) begin
                        state <= S_IDLE;
                    end
                end
          
                default: state <= S_IDLE; // fallback
            endcase
        end
    end
      
   
 
endmodule
