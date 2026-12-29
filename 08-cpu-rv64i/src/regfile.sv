module regfile #(
    parameter int XLEN=64
    )(
    input logic clk,we,
    input logic [4:0] rs1_addr,rd_addr,rs2_addr,
    input logic [XLEN-1:0] rd_data,
    output logic [XLEN-1:0] rs1_data,rs2_data
 ); 
    logic [XLEN-1:0] reg_mem [0:31];

    always_ff @( posedge clk) begin //ecriture
        if (we && rd_addr!=5'd0) begin 
            reg_mem[rd_addr]<=rd_data;
            
        end

    end

    //lecture

    assign rs1_data = (we && rd_addr != 5'd0 && rd_addr == rs1_addr) ? rd_data :
                  (rs1_addr == 5'd0) ? '0 : reg_mem[rs1_addr];

    assign rs2_data = (we && rd_addr != 5'd0 && rd_addr == rs2_addr) ? rd_data :
                  (rs2_addr == 5'd0) ? '0 : reg_mem[rs2_addr];


endmodule

