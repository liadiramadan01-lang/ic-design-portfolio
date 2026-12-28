module mem_wb_reg import cpu_pkg::*; #(
    parameter int XLEN =64
 ) (
    input logic clk,rst,reg_write_in,
    input logic [4:0] rd_in,
    input logic [XLEN-1:0] pc4_in,alu_result_in,
    input wb_sel_t wb_sel_in,
    output logic reg_write_out,
    output logic [4:0] rd_out,
    output logic [XLEN-1:0] pc4_out,alu_result_out,
    output wb_sel_t wb_sel_out
);

   always_ff @(posedge clk or posedge rst) begin
        if(rst) begin 
            reg_write_out<=0;
            rd_out<='0;
            pc4_out<='0;
            alu_result_out<='0;
            wb_sel_out<=WB_alu;
        end
        else begin 
            reg_write_out<=reg_write_in;
            rd_out<=rd_in;
            pc4_out<=pc4_in;
            alu_result_out<=alu_result_in;
            wb_sel_out<=wb_sel_in;
        end
   end 

endmodule

