`timescale 1ns/1ps

module data_mem_tb;

    //parameter 
    localparam int XLEN=64;
    localparam int DEPTH=4096;

    // signaux
    logic clk,mem_read,mem_write,misaligned;
    logic [2:0] funct3;
    logic [$clog2(DEPTH)-1:0]addr;
    logic [XLEN-1:0] w_data,r_data;

    //instantiation
    data_mem #(
        .XLEN(XLEN),
        .DEPTH(DEPTH)
    ) dut(
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .addr(addr),
        .misaligned(misaligned),
        .funct3(funct3),
        .w_data(w_data),
        .r_data(r_data)
    );

    int N_err = 0;
    
    //test ecriture
    task store(
        input logic [$clog2(DEPTH)-1:0] addr_in,
        input logic [2:0] funct3_in,
        input logic [XLEN-1:0] data_in
     );
        mem_write=1;
        mem_read=0;
        addr=addr_in;
        funct3=funct3_in;
        w_data=data_in;
       
        @(posedge clk);
        #1;
        mem_write=0;
        
    endtask
    
    //test lecture
    task load(
        input logic [$clog2(DEPTH)-1:0] addr_in,
        input logic [2:0] funct3_in,
        input logic [XLEN-1:0] excepted_data,
        input string name
     );
        mem_write=0;
        mem_read=1;
        addr=addr_in;
        funct3=funct3_in;

        @(posedge clk);
        #1;

        if (r_data===excepted_data) begin
            $display("OK |text :%0s ", name);
        end else begin
            N_err=N_err+1;
            $display("ERR | read data= %0d | Attendu = %0d", r_data, excepted_data);
        end
        mem_read=0;

    endtask

    //test alignement
    task misal(
        input logic [$clog2(DEPTH)-1:0] addr_in,
        input logic [2:0] funct3_in,
        input logic  excepted_misal,
        input string name
     );
        addr=addr_in;
        funct3=funct3_in;

        #1;
        if (excepted_misal===misaligned) begin
            $display("OK | ");
        end else begin
            N_err=N_err+1;
            $display("ERR | misaligned= %0d | Attendu = %0d", misaligned, excepted_misal);
        end
    endtask

    //horloge
    initial clk=0;
    always #10 clk=~clk;

    initial begin 
        $dumpfile("build/data_mem_tb.vcd");
        $dumpvars(0,data_mem_tb);

        $display("DEBUT DE LA SIMULATION");

        mem_read='0;
        mem_write='0; 
        funct3='0; 
        addr='0; 
        w_data='0;

        // ---- 1. sd puis ld à la même adresse (test clé) ----
        store(12'd0, 3'b011, 64'h0102030405060708);
        load (12'd0, 3'b011, 64'h0102030405060708, "sd puis ld meme adresse");

        // ---- 2. little-endian : lbu aux 8 octets ----
        load(12'd0, 3'b100, 64'h08, "lbu +0");
        load(12'd1, 3'b100, 64'h07, "lbu +1");
        load(12'd2, 3'b100, 64'h06, "lbu +2");
        load(12'd3, 3'b100, 64'h05, "lbu +3");
        load(12'd4, 3'b100, 64'h04, "lbu +4");
        load(12'd5, 3'b100, 64'h03, "lbu +5");
        load(12'd6, 3'b100, 64'h02, "lbu +6");
        load(12'd7, 3'b100, 64'h01, "lbu +7");

        // ---- 3. lh/lhu/lw/lwu sur ces données ----
        load(12'd0, 3'b101, 64'h0708,       "lhu +0");
        load(12'd2, 3'b101, 64'h0506,       "lhu +2");
        load(12'd0, 3'b110, 64'h05060708,   "lwu +0");
        load(12'd4, 3'b110, 64'h01020304,   "lwu +4");

        // ---- 4. extension de signe : octet 0x80 ----
        store(12'd16, 3'b000, 64'h80);
        load (12'd16, 3'b000, 64'hFFFFFFFFFFFFFF80, "lb 0x80 (signe)");
        load (12'd16, 3'b100, 64'h0000000000000080, "lbu 0x80 (zeros)");
        store(12'd64, 3'b000, 64'h7F);
        load (12'd64, 3'b000, 64'h000000000000007F, "lb 0x7F (positif)");

        // ---- 5. demi-mot 0x8001 ----
        store(12'd24, 3'b001, 64'h8001);
        load (12'd24, 3'b001, 64'hFFFFFFFFFFFF8001, "lh 0x8001 (signe)");
        load (12'd24, 3'b101, 64'h0000000000008001, "lhu 0x8001 (zeros)");

        // ---- 6. mot 0x80000001 ----
        store(12'd32, 3'b010, 64'h80000001);
        load (12'd32, 3'b010, 64'hFFFFFFFF80000001, "lw 0x80000001 (signe)");
        load (12'd32, 3'b110, 64'h0000000080000001, "lwu 0x80000001 (zeros)");

        // ---- 7. sb ne modifie pas les voisins ----
        store(12'd40, 3'b011, 64'h1122334455667788);
        store(12'd43, 3'b000, 64'hAA);
        load (12'd40, 3'b011, 64'h11223344AA667788, "sb a +3, voisins intacts");

        // ---- 8. sd à la dernière adresse alignée ----
        store(12'd4088, 3'b011, 64'hCAFEBABE12345678);
        load (12'd4088, 3'b011, 64'hCAFEBABE12345678, "sd/ld fin de memoire");

        // store désaligné : mémoire intacte
        store(12'd2, 3'b010, 64'hFFFFFFFF);   // sw à 2 : désaligné, doit être ignoré
        load (12'd2, 3'b100, 64'h06, "sw desaligne: octet 2 intact");
        load (12'd5, 3'b100, 64'h03, "sw desaligne: octet 5 intact");

        // ---------- misaligned : 1 par taille, aligne / desaligner----------
        misal(12'd3, 3'b000, 1'b0, "lb jamais desaligne");
        misal(12'd0, 3'b001, 1'b0, "lh a 0 aligne");
        misal(12'd1, 3'b001, 1'b1, "lh a 1 desaligne");
        misal(12'd4, 3'b010, 1'b0, "lw a 4 aligne");
        misal(12'd2, 3'b010, 1'b1, "lw a 2 desaligne");
        misal(12'd8, 3'b011, 1'b0, "ld a 8 aligne");
        misal(12'd4, 3'b011, 1'b1, "ld a 4 desaligne");

        // ---------- load desaligne bloque, store desaligne sans effet, mem_read=0 ----------
        load   (12'd0, 3'b011, 64'h0102030405060708, "reference ld a 0");
        load   (12'd1, 3'b001, 64'h0102030405060708, "lh desaligne: r_data inchange");
        store  (12'd4, 3'b011, 64'hFFFFFFFFFFFFFFFF);  // sd desaligne
        load   (12'd0, 3'b011, 64'h0102030405060708, "sd desaligne: octets 0-7 intacts");
        load   (12'd8, 3'b011, 64'h0,                "sd desaligne: octets 8-11 intacts");

        if (N_err==0) begin
            $display("TOUT LES TESTS PASSENT");
        end else begin
            $display("N erreurs=%0d", N_err);
        end

        $display("FIN DE LA SIMULATION");
        $finish;
    end
endmodule


