`timescale 1ns/1ps

module forwarding_unit_tb import cpu_pkg::*;;

    //Declaration de signaux
    logic reg_write_mem, reg_write_wb;
    logic [4:0] rs1_ex, rs2_ex ,rd_wb ,rd_mem;
    fwd_t fwd_a,fwd_b;

    //Instanciation du dut
    forwarding_unit dut(
        .reg_write_mem(reg_write_mem),
        .reg_write_wb(reg_write_wb),
        .rs1_ex(rs1_ex),
        .rs2_ex(rs2_ex),
        .rd_wb(rd_wb),
        .rd_mem(rd_mem),
        .fwd_a(fwd_a),
        .fwd_b(fwd_b)
    );

    int nb_err=0;

    task forwarding_test(
        input logic reg_write_mem_in, reg_write_wb_in,
        input logic [4:0] rs1_ex_in, rs2_ex_in ,rd_wb_in ,rd_mem_in,
        input fwd_t fwd_a_excep,fwd_b_excep,
        input string name

     );
        reg_write_mem=reg_write_mem_in;
        reg_write_wb= reg_write_wb_in;
        rs1_ex=rs1_ex_in;
        rs2_ex=rs2_ex_in;
        rd_wb=rd_wb_in;
        rd_mem=rd_mem_in;

        #20;
        if ((fwd_a_excep===fwd_a)&&(fwd_b_excep===fwd_b)) begin
            $display("FORWARDING  OK");
            
        end
        else begin
            nb_err=nb_err+1;
            $display("ERROR FORWARDING");
            $display("  A attendu=%b, obtenu=%b", fwd_a_excep, fwd_a);
            $display("  B attendu=%b, obtenu=%b", fwd_b_excep, fwd_b);
            
        end
        
    endtask


    initial begin 
        $dumpfile("build/forwarding_unit_tb.vcd");
        $dumpvars(0,forwarding_unit_tb);
        
        $display("DEBUT DE LA SIMULATION");
        // 1. rd = x0 : jamais de forwarding
        forwarding_test(1, 1, 5'd0, 5'd0, 5'd0, 5'd0, FWD_NONE, FWD_NONE, "rd=x0");
        // 2. reg_write = 0 : pas de forwarding malgré numéros identiques
        forwarding_test(0, 0, 5'd3, 5'd4, 5'd3, 5'd4, FWD_NONE, FWD_NONE, "reg_write=0");
        // 3. MEM et WB correspondent tous deux (rs1=3) : EX/MEM gagne
        forwarding_test(1, 1, 5'd3, 5'd9, 5'd3, 5'd3, FWD_MEM, FWD_NONE, "priorite MEM sur WB");
        // 4. seul MEM/WB correspond
        forwarding_test(1, 1, 5'd3, 5'd4, 5'd3, 5'd7, FWD_WB, FWD_NONE, "WB seul");
        // 5. aucune correspondance
        forwarding_test(1, 1, 5'd1, 5'd2, 5'd5, 5'd6, FWD_NONE, FWD_NONE, "aucune");
        // 6. A et B indépendants : A depuis MEM, B depuis WB
        forwarding_test(1, 1, 5'd3, 5'd4, 5'd4, 5'd3, FWD_MEM, FWD_WB, "A=MEM, B=WB");
        // 7. rs1 = rs2 : les deux sorties identiques
        forwarding_test(1, 0, 5'd8, 5'd8, 5'd0, 5'd8, FWD_MEM, FWD_MEM, "rs1=rs2");

        if (nb_err == 0) begin 
        $display("TOUS LES TESTS PASSENT"); 
        end
        else begin 
            $display("N erreurs=%0d", nb_err); 
        end
        $display("FIN DE LA SIMULATION");
        $finish;
    end

    
endmodule