module dff (
    input wire d,
    input wire clk,
    output reg q
);
    always @(posedge clk) begin
        q <= d;
    end
endmodule

module pg_block (
    input wire a,
    input wire b,
    output wire p,
    output wire g
);
    assign p = a ^ b;
    assign g = a & b;
endmodule

module cla_logic (
    input wire [5:1] p,
    input wire [5:1] g,
    input wire c0,
    output wire [5:1] c
);
    assign c[1] = g[1] | (p[1] & c0);
    assign c[2] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & c0);
    assign c[3] = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1]) | 
                  (p[3] & p[2] & p[1] & c0);
    assign c[4] = g[4] | (p[4] & g[3]) | (p[4] & p[3] & g[2]) | 
                  (p[4] & p[3] & p[2] & g[1]) | (p[4] & p[3] & p[2] & p[1] & c0);
    assign c[5] = g[5] | (p[5] & g[4]) | (p[5] & p[4] & g[3]) | 
                  (p[5] & p[4] & p[3] & g[2]) | (p[5] & p[4] & p[3] & p[2] & g[1]) |
                  (p[5] & p[4] & p[3] & p[2] & p[1] & c0);
endmodule

module sum_block (
    input wire [5:1] p,
    input wire [5:1] c,
    input wire c0,
    output wire [5:1] sum
);
    assign sum[1] = p[1] ^ c0;
    assign sum[2] = p[2] ^ c[1];
    assign sum[3] = p[3] ^ c[2];
    assign sum[4] = p[4] ^ c[3];
    assign sum[5] = p[5] ^ c[4];
endmodule

module cla_adder_core (
    input wire [5:1] a,
    input wire [5:1] b,
    output wire [5:1] sum,
    output wire cout
);
    wire [5:1] p, g, c;
    wire c0;
    
    assign c0 = 1'b0;
    
    pg_block pg1 (.a(a[1]), .b(b[1]), .p(p[1]), .g(g[1]));
    pg_block pg2 (.a(a[2]), .b(b[2]), .p(p[2]), .g(g[2]));
    pg_block pg3 (.a(a[3]), .b(b[3]), .p(p[3]), .g(g[3]));
    pg_block pg4 (.a(a[4]), .b(b[4]), .p(p[4]), .g(g[4]));
    pg_block pg5 (.a(a[5]), .b(b[5]), .p(p[5]), .g(g[5]));
    
    cla_logic cla (.p(p), .g(g), .c0(c0), .c(c));
    
    sum_block sum_gen (.p(p), .c(c), .c0(c0), .sum(sum));
    
    assign cout = c[5];
endmodule

module cla_adder_5bit (
    input wire [5:1] a,
    input wire [5:1] b,
    input wire clk,
    output wire [5:1] sum,
    output wire cout
);
    wire [5:1] a_reg, b_reg;
    wire [5:1] sum_comb;
    wire cout_comb;
    
    dff dff_a1 (.d(a[1]), .clk(clk), .q(a_reg[1]));
    dff dff_a2 (.d(a[2]), .clk(clk), .q(a_reg[2]));
    dff dff_a3 (.d(a[3]), .clk(clk), .q(a_reg[3]));
    dff dff_a4 (.d(a[4]), .clk(clk), .q(a_reg[4]));
    dff dff_a5 (.d(a[5]), .clk(clk), .q(a_reg[5]));
    
    dff dff_b1 (.d(b[1]), .clk(clk), .q(b_reg[1]));
    dff dff_b2 (.d(b[2]), .clk(clk), .q(b_reg[2]));
    dff dff_b3 (.d(b[3]), .clk(clk), .q(b_reg[3]));
    dff dff_b4 (.d(b[4]), .clk(clk), .q(b_reg[4]));
    dff dff_b5 (.d(b[5]), .clk(clk), .q(b_reg[5]));
    
    cla_adder_core adder (
        .a(a_reg),
        .b(b_reg),
        .sum(sum_comb),
        .cout(cout_comb)
    );
    
    dff dff_sum1 (.d(sum_comb[1]), .clk(clk), .q(sum[1]));
    dff dff_sum2 (.d(sum_comb[2]), .clk(clk), .q(sum[2]));
    dff dff_sum3 (.d(sum_comb[3]), .clk(clk), .q(sum[3]));
    dff dff_sum4 (.d(sum_comb[4]), .clk(clk), .q(sum[4]));
    dff dff_sum5 (.d(sum_comb[5]), .clk(clk), .q(sum[5]));
    
    dff dff_cout (.d(cout_comb), .clk(clk), .q(cout));
endmodule

module tb_cla_adder;
    reg [5:1] a, b;
    reg clk;
    wire [5:1] sum;
    wire cout;
    
    cla_adder_5bit uut (
        .a(a),
        .b(b),
        .clk(clk),
        .sum(sum),
        .cout(cout)
    );
    
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    initial begin
        $dumpfile("cla_adder.vcd");
        $dumpvars(0, tb_cla_adder);
        
        a = 5'b00000;
        b = 5'b00000;
        
        #10;
        a = 5'b00000; b = 5'b00000;
        #20 $display("Test 1: %b + %b = %b, cout = %b", a, b, sum, cout);
        
        #10;
        a = 5'b00101; b = 5'b00011;
        #20 $display("Test 2: %b + %b = %b, cout = %b", a, b, sum, cout);
        
        #10;
        a = 5'b01111; b = 5'b01111;
        #20 $display("Test 3: %b + %b = %b, cout = %b", a, b, sum, cout);
        
        #10;
        a = 5'b11111; b = 5'b00001;
        #20 $display("Test 4: %b + %b = %b, cout = %b", a, b, sum, cout);
        
        #10;
        a = 5'b10001; b = 5'b01110;
        #20 $display("Test 5: %b + %b = %b, cout = %b", a, b, sum, cout);
        
        #10;
        a = 5'b11111; b = 5'b11111;
        #20 $display("Test 6: %b + %b = %b, cout = %b", a, b, sum, cout);
        
        #20 $finish;
    end
    
    initial begin
        $monitor("Time=%0t | a=%b b=%b | sum=%b cout=%b", 
                 $time, a, b, sum, cout);
    end
endmodule
