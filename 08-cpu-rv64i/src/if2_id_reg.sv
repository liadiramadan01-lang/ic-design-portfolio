module if2_id_reg #(
    parameter int XLEN=64
 )(
    input logic clk,rst,flush,write,
    input logic [XLEN-1:0] pc_in,
    input logic [31:0] instr_in,
    output logic [XLEN-1:0] pc_out,
    output logic [31:0] instr_out
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            instr_out<=32'h00000013;//NOP
            pc_out<='0;
        end 
        else if (flush) begin
            instr_out<=32'h00000013;//NOP
            pc_out<='0;
        end
        else if (write) begin
            instr_out<=instr_in;
            pc_out<=pc_in;
        end
        
    end
    
endmodule