module data_mem #(
    parameter int XLEN=64,
    parameter int DEPTH=4096
 ) (
    input logic clk,mem_read,mem_write,
    output logic misaligned ,
    input logic [2:0] funct3,
    input logic [$clog2(DEPTH)-1:0]addr,
    input logic [XLEN-1:0] w_data,
    output logic [XLEN-1:0] r_data

 );
    logic [7:0] data_mem[0:DEPTH-1];
    
    int taille=1;

    initial begin
        r_data = '0;
        for (int i=0; i<DEPTH; ++i) begin
            data_mem[i]='0;
        end     
    end

    always_comb begin 
        case (funct3[1:0])
            2'b00:begin //byte
                taille=1;
                misaligned=0;
            end 
            2'b01:begin //half
                taille=2;
                misaligned=(addr[0] !=1'b0);
            end 
            2'b10:begin //word
                taille=4;
                misaligned=(addr[1:0] !=2'b00);
            end 
            2'b11:begin //double-word
                taille=8;
                misaligned=(addr[2:0] !=3'b000);
            end 
        endcase
        
        
    end

    always_ff @(posedge clk) begin   

        logic [XLEN-1:0] intern_read;
        intern_read='0;

        //ecriture
        if (mem_write==1'b1 && !misaligned) begin  //SB,SH,SW,SD
            for (int i=0; i<taille; ++i) begin
                data_mem[addr+i]<=w_data[8*i+:8];
            end
            
        end 

        //lecture
        else if (funct3[2]==1'b0 && mem_read==1'b1 && !misaligned) begin //signed
            
            for (int i=0; i<taille; ++i) begin
                intern_read[8*i+:8]=data_mem[addr+i];
            end

            case (funct3[1:0])
                2'b00: begin   //lb                               
                    r_data<={{56{intern_read[7]}},intern_read[7:0]};
                end
                2'b01: begin //lh                 
                    r_data<={{48{intern_read[15]}},intern_read[15:0]};
                end
                2'b10: begin    //lw               
                    r_data<={{32{intern_read[31]}},intern_read[31:0]};
                end
                2'b11: begin      //ld                   
                    r_data<=intern_read;
                end
                
            endcase
        end 
        else if (funct3[2]==1'b1 && mem_read==1'b1 && !misaligned) begin

            for (int i=0; i<taille; ++i) begin
                intern_read[8*i+:8]=data_mem[addr+i];
            end
                 
            case (funct3[1:0])
                2'b00:begin //lbu                   
                    r_data<={{56'b0},intern_read[7:0]};
                end       
                2'b01:begin //lhu              
                    r_data<={{48'b0},intern_read[15:0]};
                end       
                2'b10:begin //lwu                  
                    r_data<={{32'b0},intern_read[31:0]};
                end       
                
                default: begin
                    r_data <= '0;
                end
            endcase
        end

    end
endmodule
