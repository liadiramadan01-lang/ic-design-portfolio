`timescale 1ns/1ps

module regfile_tb;

    parameter XLEN = 64;
    //declaration des signaux
    logic clk,we;
    logic [4:0] rs1_addr,rd_addr,rs2_addr;
    logic [XLEN-1:0] rs1_data,rs2_data, rd_data;
    


    //instanciation du module
    regfile #(
        .XLEN(64)
     ) dut(
        .clk(clk),
        .we(we),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .rd_data(rd_data)

    );

    //initialisation de l horloge
    initial clk=0;
    always #10 clk=~clk;
    
        int N_err = 0;

    task write(input logic [4:0] write_addr, input logic [63:0] write_data);
        @(negedge clk);
        we = 1; 
        rd_addr = write_addr; 
        rd_data = write_data;
        @(negedge clk);
        we = 0;
    endtask

    task read(input logic [4:0] a1, a2, input logic [63:0] exp1, exp2, input string name);
        rs1_addr = a1;
        rs2_addr = a2;
        #5;
        if (rs1_data === exp1 && rs2_data === exp2) begin 
            $display("OK  | %s", name);
        end
        else begin
            N_err++;
            $display("ERR | %s | rs1=%0h (att %0h) | rs2=%0h (att %0h)", name, rs1_data, exp1, rs2_data, exp2);
        end
    endtask

    // Bypass : we, rd et rs positionnés ensemble, lecture AVANT le front
    task bypass(input logic we_in, input logic [4:0] rd, input logic [63:0] data,
            input logic [4:0] a1, a2, input logic [63:0] exp1, exp2, input string name);

        
        @(negedge clk);
        we = we_in;
        rd_addr = rd; 
        rd_data = data; 
        rs1_addr = a1; 
        rs2_addr = a2;
        #1;
        if (rs1_data === exp1 && rs2_data === exp2) begin
            $display("OK  | %s", name);
        end
        else begin
            N_err++;
            $display("ERR | %s | rs1=%0h (att %0h) | rs2=%0h (att %0h)", name, rs1_data, exp1, rs2_data, exp2);
        end
        we = 0;   // coupé avant le front , rien n'est ecrit
    endtask

    logic [63:0] r1, r2;
    initial begin

        $dumpfile("build/regfile_tb.vcd");
        $dumpvars(0,regfile_tb);

        $display("DEBUT DE LA SIMULATION");
       
        we = 0; 
        rd_addr = 0; 
        rd_data = 0; 
        rs1_addr = 0; 
        rs2_addr = 0;
        @(posedge clk);

        write(5'd1, 64'hA5A5A5A5C3C3C3C3);
        write(5'd2, 64'hC3C3C3C3BAF99E19);
        read(5'd1, 5'd2, 64'hA5A5A5A5C3C3C3C3, 64'hC3C3C3C3BAF99E19, "lecture rs1+rs2");

        write(5'd0, 64'hEAB5A5A5C3C3C3FA);
        read(5'd0, 5'd0, '0, '0, "x0 reste a 0");

        write(5'd5, 64'hEAB5A5A5C3C3C3FA);
        write(5'd5, 64'h1A2535A5C3536398);
        read(5'd5, 5'd5, 64'h1A2535A5C3536398, 64'h1A2535A5C3536398, "derniere ecriture x5");

        // ---- bypass ----
        @(posedge clk);
        bypass(1, 5'd1, 64'h1234, 5'd1, 5'd2, 64'h1234, 64'hC3C3C3C3BAF99E19, "bypass rs1 seul");
        bypass(1, 5'd2, 64'h5678, 5'd1, 5'd2, 64'hA5A5A5A5C3C3C3C3, 64'h5678, "bypass rs2 seul");
        bypass(1, 5'd1, 64'h9999, 5'd1, 5'd1, 64'h9999, 64'h9999, "bypass rs1 et rs2");
        bypass(1, 5'd0, 64'hFFFF, 5'd0, 5'd0, '0, '0, "rd=x0 : pas de bypass");
        bypass(0, 5'd1, 64'h1234, 5'd1, 5'd2, 64'hA5A5A5A5C3C3C3C3, 64'hC3C3C3C3BAF99E19, "we=0 : pas de bypass");
        read(5'd1, 5'd2, 64'hA5A5A5A5C3C3C3C3, 64'hC3C3C3C3BAF99E19, "bypass n'a rien ecrit");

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
