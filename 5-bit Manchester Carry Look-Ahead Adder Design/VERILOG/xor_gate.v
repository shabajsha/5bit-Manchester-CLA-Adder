// xor_gate.v
// XOR gate for generating propagate signals

module xor_gate (
    input  wire in_a,
    input  wire in_b,
    output wire out
);

assign out = in_a ^ in_b;

endmodule