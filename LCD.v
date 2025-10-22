`timescale 1ns/1ps

module LCD(

    input [3:0] in1,in2,   // cei doi nibbles care vor fi afi?a?i pe 7-segmente
    input clk, rst, ok, puls,
    input CS,              // semnal chip select 
    input  [3:0] cntr,     // contor 
    output reg [6:0] seg,  // segmentele display-ului 7-segmente
    output reg [3:0] an    // anodurile 
);

    // divider pentru a ob?ine un clock de ~1ms (din clock-ul principal)
    reg [17:0] clk_divider=0;
    reg clk_1ms=0;

    // registre pentru a salva valorile primite pe in1 ?i in2
    reg [3:0] in1_bun,in1_bun_bun,in2_bun_bun,in2_bun;
   
    // FSM pentru copierea valorilor în registre doar în anumite condi?ii
    reg [1:0] state_copy;
   
   // FSM pentru copierea valorilor intrare atunci când CS se schimb?
   always @(posedge clk) begin
        if(rst==0) begin
           in1_bun<=0;
           in2_bun<=0;
           in1_bun_bun <=0;
           in2_bun_bun <=0;
           state_copy<=0;
        end
        else begin
            case(state_copy) 
                
                2'b00: begin
                    if(cntr==1) begin
                        state_copy<=state_copy+1; // intr? în starea urm?toare când cntr=1
                    end
                end
                    
                2'b01: begin
                    if(CS==0) begin
                        // când CS este activ, salveaz? valorile de intrare
                        in1_bun<=in1;
                        in2_bun<=in2;
                    end
                            
                    if(CS==1) 
                        state_copy <=0; // când CS revine 1, reseteaz? starea
                end                
                
                default: begin
                    state_copy<=0;
                end
            endcase
        end
   end
    
    // clock divider -> genereaz? semnalul clk_1ms
    always @(posedge clk) begin
        if(clk_divider == 100000) begin // la 100.000 de cicluri => toggle la clk_1ms
            clk_divider<=0;
            clk_1ms<=1;
        end
        else begin
            clk_divider <=clk_divider+1;
            clk_1ms<=0;
        end
    end
    
    // registru care selecteaz? ce valoare se afi?eaz? pe 7-segmente
    reg [3:0] out;
    
    // afi?are pe 7-segmente în func?ie de "out"
    always @(posedge clk) begin
        if(rst==0) begin
            seg=7'b1000000; // afi?eaz? 0 la reset
        end
        else begin 
            if(clk_1ms ==1) begin
                if(ok==0 && puls==0) begin
                    // maparea codului binar la segmentele display-ului
                    case (out)
                        4'd1: seg = 7'b1111001;  
                        4'd2: seg = 7'b0100100;
                        4'd3: seg = 7'b0110000;
                        4'd4: seg = 7'b0011001;
                        4'd5: seg = 7'b0010010;
                        4'd6: seg = 7'b0000010;
                        4'd7: seg = 7'b1111000;
                        4'd8: seg = 7'b0000000;
                        4'd9: seg = 7'b0010000;
                        4'b1010 : seg = 7'b0001000;   // A
                        4'b1011 : seg = 7'b0000011;   // b
                        4'b1100 : seg = 7'b1000110;   // C
                        4'b1101 : seg = 7'b0100001;   // d
                        4'b1110 : seg = 7'b0000110;   // E
                        4'b1111 : seg = 7'b0001110;   // F
                        default: seg = 7'b1000000;   // default -> 0
                    endcase
                end
                else begin
                    // dac? ok/puls nu permit afi?area -> for?eaz? E (eroare)
                    seg = 7'b0000110; 
                end
            end
        end
    end
       
    // FSM pentru multiplexarea cifrelor pe display-ul cu mai multe digite
    reg [1:0] state;
    
    always @(posedge clk) begin
        if(rst==0) begin
            out<=0;
            an<=4'b0000;
            state<=0;
        end
        else if(puls==0 && ok==0 && clk_1ms ==1) begin
            case(state)
            
            2'b00: begin
                state <= state+1;
                out<=in1_bun;      // afi?eaz? prima cifr?
                an <= 4'b0111;     // activeaz? primul digit
            end
            
            2'b01: begin
                state <= 0;
                out<=in2_bun;      // afi?eaz? a doua cifr?
                an <=4'b1011;      // activeaz? al doilea digit
            end
              
            default: begin
                state<=0;
                out<=4'b0000;
                an<=4'b0000;
            end
            endcase
        end 
    end
endmodule
