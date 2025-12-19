// and_gate.v
// AND gate for generating generate signals

module and_gate (
    input  wire in_a,
    input  wire in_b,
    output wire out
);

assign out = in_a & in_b;

endmodule