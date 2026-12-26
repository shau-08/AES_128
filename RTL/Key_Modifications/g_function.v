module g_function #(parameter N = 8'h00)(
    input wire [31:0] data_in,
    output wire [31:0] data_out

);
/* 
    This module implements the g_function used in the AES key expansion process.
    It takes a 32-bit input data_in, rotates it, substitutes each byte using the S-Box,
    and then XORs the result with a round constant (Rcon) based on the parameter N.

    The g_function is defined as follows:
    1. Rotate the input data_in by 8 bits to the left.
    2. Substitute each byte of the rotated data using the S-Box.
    3. XOR the substituted data with the Rcon value corresponding to the round number N.
*/
    wire [31:0] rotated_data;
    wire [31:0] substituted_data;
    wire [31:0] rcon_data;

    assign rotated_data = {data_in[23:0], data_in[31:24]};

    Sub_Bytes #(32) sbox(.data_in(rotated_data), .data_out(substituted_data));

    assign rcon_data = {N, 24'h0};

    assign data_out = substituted_data ^ rcon_data;

endmodule