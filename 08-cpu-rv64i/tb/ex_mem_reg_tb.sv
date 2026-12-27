`timescale 1ns/1ps

module ex_mem_reg_tb import cpu_pkg::*;;

    localparam int XLEN = 64;
    localparam int W = 3*XLEN + 5 + 3 + 2 + 3;   // 3 données 64 bits, rd, funct3, wb_sel, 3 contrôles

    // signaux d'entrée 
    logic clk,rst,mem_read_in,mem_write_in,reg_write_in;
    logic [4:0] rd_in;
    logic [2:0] funct3_in;
    logic [XLEN-1:0] rs2_data_in,pc4_in,alu_result_in;
    wb_sel_t wb_sel_in;
    // signaux de sortie 
    logic mem_read_out,mem_write_out,reg_write_out;
    logic [4:0] rd_out;
    logic [2:0] funct3_out;
    logic [XLEN-1:0] rs2_data_out,pc4_out,alu_result_out;
    wb_sel_t wb_sel_out;

    // instanciation  
    ex_mem_reg #(.XLEN(XLEN)) dut (.*);

    wire [W-1:0] out_vec = {mem_read_out,mem_write_out,reg_write_out,rd_out,funct3_out,rs2_data_out,pc4_out,alu_result_out,wb_sel_out};
    wire [W-1:0] in_vec = {mem_read_in,mem_write_in,reg_write_in,rd_in,funct3_in,rs2_data_in,pc4_in,alu_result_in,wb_sel_in};

    int N_err = 0;

    task check(input string name, input logic [W-1:0] exp);
        #1;
        if (out_vec === exp) begin 
            $display("OK  | %s", name);
        end
        else begin
            N_err++;
            $display("ERR | %s", name);
            $display("  lu     = %h", out_vec);
            $display("  attendu= %h", exp);
        end
    endtask

    // horloge 
    initial clk=0;
    always #10 clk=~clk;

    initial begin
        $dumpfile("build/ex_mem_reg_tb.vcd");
        $dumpvars(0, ex_mem_reg_tb);
        $display("DEBUT DE LA SIMULATION");

        // Motifs distincts, contrôles à 1
        mem_read_in=1; mem_write_in=1; reg_write_in=1;
        rd_in=5'd13; funct3_in=3'b101;
        rs2_data_in=64'h2222_2222_2222_2222; pc4_in=64'h3333_3333_3333_3333;
        alu_result_in=64'h4444_4444_4444_4444; wb_sel_in=WB_pc4;

        // 1. reset
        rst=1;
        check("reset asynchrone", '0);
        rst=0;

        // 2. chargement
        @(posedge clk);
        check("chargement", in_vec);

        // 3. nouvelles valeurs
        mem_read_in=0; mem_write_in=0; reg_write_in=1;
        rd_in=5'd31; funct3_in=3'b010;
        rs2_data_in=64'hFFFF_FFFF_FFFF_FFF0; pc4_in=64'h0000_0000_0000_0004;
        alu_result_in=64'h8000_0000_0000_0001; wb_sel_in=WB_mem;
        @(posedge clk);
        check("nouvelles valeurs", in_vec);

        // 4. propagation sur un 2e front sans changement d'entrée
        @(posedge clk);
        check("stable", in_vec);

        // 5. reset en cours d'exécution
        rst=1;
        check("reset en cours", '0);
        rst=0;

        if (N_err == 0) begin
            $display("TOUS LES TESTS PASSENT");
        end
        else  begin
            $display("N erreurs=%0d", N_err);
        end

        $display("FIN DE LA SIMULATION");
        $finish;
    end

endmodule