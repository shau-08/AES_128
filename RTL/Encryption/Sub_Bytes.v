module Sub_Bytes#(parameter N=128)(
    input wire [N-1:0] data_in,
    output wire [N-1:0] data_out
);
/*
    This module implements the S-Box substitution used in the AES encryption process.
    It takes an 8-bit input data_in and produces an 8-bit output data_out by substituting
    the input byte using a predefined S-Box lookup table.

    The S-Box is a non-linear substitution table that provides confusion in the AES algorithm,
    making it resistant to linear and differential cryptanalysis.
*/
reg [7:0] sbox_table [0:255];
integer i;
reg [N-1:0] temp_data_out;
initial begin

    $readmemh("C:/Users/shaur/OneDrive - Indian Institute of Technology Guwahati/Desktop/Projects_Digital/AES_128/FW/S_Box.hex", sbox_table);

    end
always @(*) begin
    for (i = 0; i < N/8; i = i + 1) begin : sbox_loop
        temp_data_out[i*8 +: 8] = sbox_table[data_in[i*8 +: 8]];
    end

    
end
assign data_out = temp_data_out;

endmodule
