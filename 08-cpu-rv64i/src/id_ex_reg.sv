module id_ex_reg import cpu_pkg::*; #(
    parameter int XLEN=64
 )(
    input logic  clk, rst, flush,  //commande du module
    input logic [XLEN-1:0] pc_in,rs1_data_in,rs2_data_in,imm_in,
    input logic [4:0] rd_in,rs1_in,rs2_in,
    input logic [2:0] funct3_in,
    input wb_sel_t wb_sel_in,
    input alu_op_t alu_op_in,
    input src_a_t alu_src_a_in, 
    input src_b_t alu_src_b_in,
    input logic mem_read_in,mem_write_in,is_word_in,branch_in,jump_in,jalr_sel_in,reg_write_in,

    output logic [XLEN-1:0] pc_out,rs1_data_out,rs2_data_out,imm_out,
    output logic [4:0] rd_out,rs1_out,rs2_out,
    output logic [2:0] funct3_out,
    output wb_sel_t wb_sel_out,
    output alu_op_t alu_op_out,
    output src_a_t alu_src_a_out, 
    output src_b_t alu_src_b_out,
    output logic mem_read_out,mem_write_out,is_word_out,branch_out,jump_out,jalr_sel_out,reg_write_out
 );
    always_ff @(posedge clk or posedge rst) begin 
        if(rst) begin    
            reg_write_out<=0;
            mem_read_out<=0; 
            mem_write_out<=0;
            branch_out<=0;
            jump_out<=0;
            jalr_sel_out<=0;
            pc_out<='0;
            rs1_data_out<='0;
            rs2_data_out<='0;
            imm_out<='0;
            rd_out<='0;
            rs1_out<='0;
            rs2_out<='0;
            funct3_out<='0;
            alu_op_out<='0;
            alu_src_a_out<='0;
            alu_src_b_out<='0;
            is_word_out<='0;
            wb_sel_out<='0;
        end
        else if(flush) begin 
            reg_write_out<=0;
            mem_read_out<=0; 
            mem_write_out<=0;
            branch_out<=0;
            jump_out<=0;
            jalr_sel_out<=0;
            pc_out<=pc_in;
            rs1_data_out<=rs1_data_in;
            rs2_data_out<=rs2_data_in;
            imm_out<=imm_in;
            rd_out<=rd_in;
            rs1_out<=rs1_in;
            rs2_out<=rs2_in;
            funct3_out<=funct3_in;
            alu_op_out<=alu_op_in;
            alu_src_a_out<=alu_src_a_in;
            alu_src_b_out<=alu_src_b_in;
            is_word_out<=is_word_in;            
            wb_sel_out<= wb_sel_in;
        end
        else  begin 
            reg_write_out<=reg_write_in;
            mem_read_out<=mem_read_in; 
            mem_write_out<=mem_write_in;
            branch_out<=branch_in;
            jump_out<=jump_in;
            jalr_sel_out<=jalr_sel_in;
            pc_out<=pc_in;
            rs1_data_out<=rs1_data_in;
            rs2_data_out<=rs2_data_in;
            imm_out<=imm_in;
            rd_out<=rd_in;
            rs1_out<=rs1_in;
            rs2_out<=rs2_in;
            funct3_out<=funct3_in;
            alu_op_out<=alu_op_in;
            alu_src_a_out<=alu_src_a_in;
            alu_src_b_out<=alu_src_b_in;
            is_word_out<=is_word_in;
            wb_sel_out<= wb_sel_in;
            
        end
        
    end
endmodule


