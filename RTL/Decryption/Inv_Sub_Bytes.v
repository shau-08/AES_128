module Inv_Sub_Bytes (
    input wire [127:0] data_in,
    output wire [127:0] data_out
);
/*
    This module implements the Inverse Sub Bytes transformation used in the AES decryption process.
    It takes a 128-bit input data_in and produces a 128-bit output data_out by applying the inverse
    S-box substitution to each byte of the input data.

    The inverse S-box is a lookup table that maps each byte value to its corresponding substituted
    value according to the AES specification. The substitution is performed on each byte of the
    input data independently. */
localparam N = 128;
reg [7:0] inv_sbox_table [0:255];
integer i;
reg [N-1:0] temp_data_out;

initial begin
    $readmemh("C:/Users/shaur/OneDrive - Indian Institute of Technology Guwahati/Desktop/Projects_Digital/AES_128/FW/Inv_S_Box.hex", inv_sbox_table);
end

always @(*) begin
    for (i = 0; i < N/8; i = i + 1) begin : inv_sbox_loop
        temp_data_out[i*8 +: 8] = inv_sbox_table[data_in[i*8 +: 8]];
    end
end

assign data_out = temp_data_out;

endmodule