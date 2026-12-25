`timescale 1ns/1ps

module id_ex_reg_tb import cpu_pkg::*;;

    localparam int XLEN = 64;
    localparam int W    = 4*XLEN + 15 + 3 + 4 + 1 + 1 + 2 + 7;   // 289 bits

    logic clk, rst, flush;
    logic [XLEN-1:0] pc_in, rs1_data_in, rs2_data_in, imm_in;
    logic [4:0] rd_in, rs1_in, rs2_in;
    logic [2:0] funct3_in;
    alu_op_t alu_op_in;
    src_a_t  alu_src_a_in;
    src_b_t  alu_src_b_in;
    wb_sel_t wb_sel_in;
    logic mem_read_in, mem_write_in, is_word_in, branch_in, jump_in, jalr_sel_in, reg_write_in;

    logic [XLEN-1:0] pc_out, rs1_data_out, rs2_data_out, imm_out;
    logic [4:0] rd_out, rs1_out, rs2_out;
    logic [2:0] funct3_out;
    alu_op_t alu_op_out;
    src_a_t  alu_src_a_out;
    src_b_t  alu_src_b_out;
    wb_sel_t wb_sel_out;
    logic mem_read_out, mem_write_out, is_word_out, branch_out, jump_out, jalr_sel_out, reg_write_out;

    id_ex_reg #(.XLEN(XLEN)) dut (.*);

    // Sorties concaténées
    wire [W-1:0] out_vec = {pc_out, rs1_data_out, rs2_data_out, imm_out, rd_out, rs1_out, rs2_out,
                            funct3_out, alu_op_out, alu_src_a_out, alu_src_b_out, wb_sel_out,
                            mem_read_out, mem_write_out, is_word_out, branch_out, jump_out,
                            jalr_sel_out, reg_write_out};

    // Attendu en chargement normal : copie des entrées
    wire [W-1:0] exp_load = {pc_in, rs1_data_in, rs2_data_in, imm_in, rd_in, rs1_in, rs2_in,
                             funct3_in, alu_op_in, alu_src_a_in, alu_src_b_in, wb_sel_in,
                             mem_read_in, mem_write_in, is_word_in, branch_in, jump_in,
                             jalr_sel_in, reg_write_in};

    // Attendu en flush : données copiées, 6 contrôles à 0 (is_word conservé)
    wire [W-1:0] exp_bubble = {pc_in, rs1_data_in, rs2_data_in, imm_in, rd_in, rs1_in, rs2_in,
                               funct3_in, alu_op_in, alu_src_a_in, alu_src_b_in, wb_sel_in,
                               1'b0, 1'b0, is_word_in, 1'b0, 1'b0, 1'b0, 1'b0};

    int N_err = 0;

    task check(input string name, input logic [W-1:0] exp);
        #1;
        if (out_vec === exp) $display("OK  | %s", name);
        else begin
            N_err = N_err + 1;
            $display("ERR | %s", name);
            $display("  lu     = %h", out_vec);
            $display("  attendu= %h", exp);
        end
    endtask

    initial clk = 0;
    always #10 clk = ~clk;

    initial begin
        $dumpfile("build/id_ex_reg_tb.vcd");
        $dumpvars(0, id_ex_reg_tb);
        $display("DEBUT DE LA SIMULATION");

        // Motif distinct par champ, tous les contrôles à 1
        pc_in = 64'h1111_1111_1111_1111;  rs1_data_in = 64'h2222_2222_2222_2222;
        rs2_data_in = 64'h3333_3333_3333_3333; imm_in = 64'h4444_4444_4444_4444;
        rd_in = 5'd7; rs1_in = 5'd11; rs2_in = 5'd19; funct3_in = 3'b101;
        alu_op_in = SRA; alu_src_a_in = src_pc; alu_src_b_in = src_imm; wb_sel_in = WB_pc4;
        mem_read_in = 1; mem_write_in = 1; is_word_in = 1; branch_in = 1;
        jump_in = 1; jalr_sel_in = 1; reg_write_in = 1;
        flush = 0; rst = 1;

        // 1. Reset asynchrone : tout à 0
        check("reset asynchrone", '0);
        rst = 0;

        // 2. Chargement normal
        @(posedge clk); check("chargement normal", exp_load);

        // 3. Flush : contrôles à 0, données copiées
        flush = 1;
        @(posedge clk); check("flush : bulle", exp_bubble);
        if (jump_out !== 1'b0 || jalr_sel_out !== 1'b0) begin
            N_err = N_err + 1; $display("ERR | la bulle garde jump/jalr_sel");
        end

        // 4. Reprise
        flush = 0;
        @(posedge clk); check("reprise apres flush", exp_load);

        // 5. Nouvelles valeurs
        pc_in = 64'hAAAA_AAAA_AAAA_AAAA; imm_in = 64'hFFFF_FFFF_FFFF_FFF0;
        rd_in = 5'd31; alu_op_in = ADD; wb_sel_in = WB_mem; jump_in = 0; is_word_in = 0;
        @(posedge clk); check("nouvelles valeurs", exp_load);

        // 6. Reset en cours d'exécution
        rst = 1; check("reset en cours", '0);
        rst = 0;

        if (N_err == 0) $display("TOUS LES TESTS PASSENT");
        else            $display("N erreurs=%0d", N_err);
        $display("FIN DE LA SIMULATION");
        $finish;
    end

endmodule