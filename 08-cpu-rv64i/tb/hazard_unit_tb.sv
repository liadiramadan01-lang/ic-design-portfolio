`timescale 1ns/1ps

module hazard_unit_tb;

    //signaux
    logic  mem_read_ex,pc_redirect;   
    logic [4:0] rd_ex, rs1_id, rs2_id;
    logic pc_write, if2_id_write, if2_id_flush, id_ex_flush;

    //instanciation
    hazard_unit dut(
        .mem_read_ex(mem_read_ex),
        .pc_redirect(pc_redirect),
        .rd_ex(rd_ex),
        .rs1_id(rs1_id),
        .rs2_id(rs2_id),
        .pc_write(pc_write),
        .if2_id_write(if2_id_write),
        .if2_id_flush(if2_id_flush),
        .id_ex_flush(id_ex_flush)
    );
    int N_err=0;
    task hazard_test(
        input logic  mem_read_ex_in,pc_redirect_in, 
        input logic [4:0] rd_ex_in, rs1_id_in, rs2_id_in,
        input logic pc_write_exp, if2_id_write_exp, if2_id_flush_exp, id_ex_flush_exp,
        input string hazard_name
    );
        mem_read_ex=mem_read_ex_in;
        pc_redirect=pc_redirect_in;
        rd_ex=rd_ex_in;
        rs1_id=rs1_id_in;
        rs2_id=rs2_id_in;
        #5;

        if ( (pc_write===pc_write_exp) && (if2_id_write===if2_id_write_exp) && (if2_id_flush===if2_id_flush_exp) && (id_ex_flush===id_ex_flush_exp)) begin
            $display("HAZARD OK |type hazard: %s",hazard_name);
        end else begin
            N_err=N_err+1;
            $display("ERR Hazard:%s ,Nombre d'erreur:%d ", hazard_name, N_err);
        end
    endtask

    //DEBUT DE LA SIMULATION

    initial begin 
        $dumpfile("build/hazard_unit_tb.vcd");
        $dumpvars(0,hazard_unit_tb);

        $display("DEBIT DE LA SIMULATION");

        hazard_test(0,0, 5'd3, 5'd1, 5'd2, 1,1,0,0, "normal");
        hazard_test(1,0, 5'd3, 5'd3, 5'd2, 0,0,0,1, "load-use sur rs1");
        hazard_test(1,0, 5'd3, 5'd1, 5'd3, 0,0,0,1, "load-use sur rs2 seul");
        hazard_test(0,1, 5'd3, 5'd1, 5'd2, 1,1,1,1, "saut pris seul");
        hazard_test(1,1, 5'd3, 5'd3, 5'd2, 1,1,1,1, "les deux : le saut domine");
        hazard_test(1,0, 5'd0, 5'd0, 5'd0, 1,1,0,0, "rd_ex=x0 : pas de stall");
        hazard_test(0,0, 5'd3, 5'd3, 5'd3, 1,1,0,0, "pas un load : pas de stall");
        hazard_test(1,0, 5'd3, 5'd1, 5'd2, 1,1,0,0, "load sans dependance");

        if (N_err == 0) begin 
            $display("TOUS LES TESTS PASSENT"); 
        end
        else begin 
            $display("N erreurs=%0d", N_err); 
        end

        $display("FIN DE LA SIMULATION");
        $finish;
    end
    
endmodule