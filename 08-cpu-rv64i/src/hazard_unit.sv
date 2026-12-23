module hazard_unit(
    input logic  mem_read_ex,pc_redirect,   //mem_read_ex 1 si l'instr en ex est load
    input logic [4:0] rd_ex, rs1_id, rs2_id,
    output logic pc_write, if2_id_write, if2_id_flush, id_ex_flush
);

    always_comb begin 
        pc_write=1;
        if2_id_write=1;
        if2_id_flush=0;
        id_ex_flush=0;
        if (pc_redirect) begin   //flush
            pc_write=1;
            if2_id_write=1;
            if2_id_flush=1;
            id_ex_flush=1;
        end
        else if(mem_read_ex && (rs1_id==rd_ex || rs2_id==rd_ex) && (rd_ex != 5'd0)) begin      // stall
            pc_write=0;
            if2_id_write=0;
            if2_id_flush=0;
            id_ex_flush=1;
        end

    end
    
endmodule


