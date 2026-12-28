`timescale 1ns/1ps

module mem_wb_reg_tb import cpu_pkg::*;;

    localparam int XLEN = 64;
    localparam int W = 2*XLEN + 5 + 2 + 1;   // 2 données 64 bits, rd, funct3, wb_sel, 1 contrôles

    // signaux d'entrée 
    logic clk,rst,reg_write_in;
    logic [4:0] rd_in;
    logic [XLEN-1:0] pc4_in,alu_result_in;
    wb_sel_t wb_sel_in;
    // signaux de sortie 
    logic reg_write_out;
    logic [4:0] rd_out;
    logic [XLEN-1:0] pc4_out,alu_result_out;
    wb_sel_t wb_sel_out;

    // instanciation  
    mem_wb_reg #(.XLEN(XLEN)) dut (.*);

    wire [W-1:0] out_vec = {reg_write_out,rd_out,pc4_out,alu_result_out,wb_sel_out};
    wire [W-1:0] in_vec = {reg_write_in,rd_in,pc4_in,alu_result_in,wb_sel_in};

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
        $dumpfile("build/mem_wb_reg_tb.vcd");
        $dumpvars(0, mem_wb_reg_tb);
        $display("DEBUT DE LA SIMULATION");

       // Motifs distincts
        reg_write_in=1; rd_in=5'd13;
        pc4_in=64'h3333_3333_3333_3333; alu_result_in=64'h4444_4444_4444_4444;
        wb_sel_in=WB_pc4;

        // 1. reset asynchrone
        rst=1;
        check("reset asynchrone", '0);
        rst=0;

        // 2. chargement
        @(posedge clk);
        check("chargement", in_vec);

        // 3. nouvelles valeurs
        reg_write_in=0; rd_in=5'd31;
        pc4_in=64'h0000_0000_0000_0004; alu_result_in=64'h8000_0000_0000_0001;
        wb_sel_in=WB_mem;
        @(posedge clk);
        check("nouvelles valeurs", in_vec);

        // 4. stable sur un front sans changement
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