`timescale 1ns/1ps

module if2_id_reg_tb;
    
    //param
    localparam int XLEN=64;

    //signaux
    logic clk,rst,flush,write;
    logic [XLEN-1:0] pc_in,pc_out;
    logic [31:0] instr_in,instr_out;
    
    int N_err=0;

    //Instanciation
    if2_id_reg #(.XLEN(64)) dut(
        .clk(clk),
        .rst(rst),
        .flush(flush),
        .write(write),
        .pc_in(pc_in),
        .pc_out(pc_out),
        .instr_in(instr_in),
        .instr_out(instr_out)
    );

    task if2_id_check(
        input logic flush_in,write_in,
        input logic [XLEN-1:0] pc_in_i,pc_out_exp,
        input logic [31:0] instr_in_i,instr_out_exp
     );
        
        flush=flush_in;
        write=write_in;
        pc_in=pc_in_i;
        instr_in=instr_in_i;

        @(posedge clk); 
        #1;
        if (instr_out_exp===instr_out && pc_out_exp===pc_out) begin
            $display("IF2/ID REGISTRE OK");
        end 
        else begin
            N_err=N_err+1;
            $display("ERR| IF2/ID PIPELINE REGISTER, N_err =%d", N_err);
            $display("PC | PC= %0d | Attendu pc = %0d", pc_out, pc_out_exp);
            $display("INSTR | INSTR= %0d | Attendu instr = %0d", instr_out, instr_out_exp);
        end
    endtask

    //horloge
    initial clk=0;
    always #10 clk=~clk;

    //simulation
    initial begin 
        $dumpfile("build/if2_id_reg_tb.vcd");
        $dumpvars(0,if2_id_reg_tb);

        $display("DEBUT DE LA SIMULATION");

        // 1. Reset
        rst = 1;
        #1;
        if2_id_check(0, 0, 64'h0, 64'h0, 32'h0, 32'h00000013);
        rst = 0;

        // 2. Chargement
        if2_id_check(0, 1, 64'h10, 64'h10, 32'hAAAA1234, 32'hAAAA1234);

        // 3. Gel
        if2_id_check(0, 0, 64'h20, 64'h10, 32'hBBBB5678, 32'hAAAA1234);

        // 4. Flush prioritaire
        if2_id_check(1, 1, 64'h30, 64'h0, 32'hCCCC9999, 32'h00000013);

        // 5. Reprise après flush
        if2_id_check(0, 1, 64'h40, 64'h40, 32'hDDDD1111, 32'hDDDD1111);

        // 6. Reset en cours
        rst = 1;
        #1;
        if2_id_check(0, 1, 64'h50, 64'h0, 32'hEEEE2222, 32'h00000013);
        rst = 0;

        // 7. Flush sans write
        if2_id_check(0, 1, 64'h60, 64'h60, 32'hFFFF1111, 32'hFFFF1111);
        if2_id_check(1, 0, 64'h70, 64'h0, 32'hBBBB2222, 32'h00000013);

        // 8. Gel après plusieurs chargements
        if2_id_check(0, 1, 64'h80, 64'h80, 32'h12345678, 32'h12345678);
        if2_id_check(0, 1, 64'h90, 64'h90, 32'hABCDEF12, 32'hABCDEF12);
        if2_id_check(0, 0, 64'hA0, 64'h90, 32'hFFFFFFFF, 32'hABCDEF12);

        if (N_err == 0) begin 
            $display("TOUS LES TESTS PASSENT"); 
        end
        else begin 
            $display("N erreurs =%0d", N_err); 
        end

        $display("FIN DE LA SIMULATION");
        $finish;
    end

endmodule

