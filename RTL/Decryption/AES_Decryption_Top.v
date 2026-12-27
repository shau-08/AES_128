module AES_Decryption_Top(
    input  wire [127:0] ciphertext,
    input  wire [127:0] key,
    output wire [127:0] plaintext
);
/*
    This module implements the top-level AES decryption process. It takes a 128-bit ciphertext and a 128-bit key as inputs,
    and produces a 128-bit plaintext as output. The decryption process consists of multiple rounds of transformations,
    including AddRoundKey, InvShiftRows, InvSubBytes, and InvMixColumns, following the AES specification.
*/
wire [1407:0] expanded_key;
Key_Expansion key_expansion_inst(.key_in(key), .key_out(expanded_key));

wire [127:0] state [0:9]; // 10 rounds of state

Add_Round_Key add_round_key_0(
    .data_in(ciphertext), .round_key(expanded_key[127:0]), .data_out(state[0]));

genvar r;
generate
    for (r = 1; r <= 9; r = r + 1) begin : round
        wire [127:0] inv_shift_out, inv_sub_out, add_round_key_out;
        Inv_Shift_Rows inv_shift_rows_inst(.data_in(state[r-1]), .data_out(inv_shift_out));
        Inv_Sub_Bytes #(.N(128)) inv_sub_bytes_inst(.data_in(inv_shift_out), .data_out(inv_sub_out));
        Add_Round_Key add_round_key_inst(
            .data_in(inv_sub_out),
            .round_key(expanded_key[127 + 128*r -: 128]),
            .data_out( add_round_key_out));
        Inv_Mix_Columns inv_mix_columns_inst(.data_in(add_round_key_out), .data_out(state[r]));
    end

endgenerate

// Final round: no InvMixColumns
wire [127:0] inv_shift_out_10, inv_sub_out_10;
Inv_Shift_Rows inv_shift_rows_10(.data_in(state[9]), .data_out(inv_shift_out_10));
Inv_Sub_Bytes #(.N(128)) inv_sub_bytes_10(.data_in(inv_shift_out_10), .data_out(inv_sub_out_10));
Add_Round_Key add_round_key_10(
    .data_in(inv_sub_out_10), .round_key(expanded_key[1407 -: 128]), .data_out(plaintext));   

endmodule