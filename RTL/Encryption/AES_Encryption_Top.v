module AES_Encryption_Top(
    input  wire [127:0] plaintext,
    input  wire [127:0] key,
    output wire [127:0] ciphertext
);
wire [1407:0] expanded_key;
Key_Expansion key_expansion_inst(.key_in(key), .key_out(expanded_key));

wire [127:0] state [0:9]; // 10 rounds of state

Add_Round_Key add_round_key_0(
    .data_in(plaintext), .round_key(expanded_key[1407 -: 128]), .data_out(state[0]));

genvar r;
generate
    for (r = 1; r <= 9; r = r + 1) begin : round
        wire [127:0] sub_out, shift_out, mix_out;
        Sub_Bytes #(.N(128)) sub_bytes_inst(.data_in(state[r-1]), .data_out(sub_out));
        Shift_Rows shift_rows_inst(.data_in(sub_out), .data_out(shift_out));
        Mix_Columns mix_columns_inst(.data_in(shift_out), .data_out(mix_out));
        Add_Round_Key add_round_key_inst(
            .data_in(mix_out),
            .round_key(expanded_key[1407 - 128*r -: 128]),
            .data_out(state[r]));
    end
endgenerate

// Final round: no MixColumns
wire [127:0] sub_out_10, shift_out_10;
Sub_Bytes #(.N(128)) sub_bytes_10(.data_in(state[9]), .data_out(sub_out_10));
Shift_Rows shift_rows_10(.data_in(sub_out_10), .data_out(shift_out_10));
Add_Round_Key add_round_key_10(
    .data_in(shift_out_10), .round_key(expanded_key[127:0]), .data_out(ciphertext));
endmodule