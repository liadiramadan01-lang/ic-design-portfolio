module forwarding_unit import cpu_pkg::*;(
    input logic reg_write_mem, reg_write_wb	,
    input logic [4:0] rs1_ex, rs2_ex ,rd_wb ,rd_mem,
    output fwd_t fwd_a,fwd_b
 );

    always_comb begin 

        fwd_a = FWD_NONE;
        fwd_b = FWD_NONE;

       if (reg_write_mem && (rd_mem != 0) && (rd_mem == rs1_ex))
            fwd_a = FWD_MEM;

        else if (reg_write_wb && (rd_wb != 0) && (rd_wb == rs1_ex))
            fwd_a = FWD_WB;

        else begin
            fwd_a=FWD_NONE;
        end

        if (reg_write_mem && (rd_mem != 0) && (rd_mem == rs2_ex))
            fwd_b = FWD_MEM;

        else if (reg_write_wb && (rd_wb != 0) && (rd_wb == rs2_ex))
            fwd_b = FWD_WB;

        else begin
            fwd_b=FWD_NONE;
        end

    end
    
endmodule



