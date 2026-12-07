module AES_Encryption_Top(
    input wire [127:0] plaintext,
    input wire [127:0] key,
    output wire [127:0] ciphertext
);


//Key Expansion
wire [1407:0] expanded_key;
Key_Expansion key_expansion_inst(
    .key_in(key),
    .key_out(expanded_key)
);

//Initial Round
wire [127:0] round_key_0 = expanded_key[1407:1280];
wire [127:0] state_0;
Add_Round_Key add_round_key_0(
    .data_in(plaintext),
    .round_key(round_key_0),
    .data_out(state_0)
); 

//Round 1

wire [127:0] sub_out1;
wire [127:0] shift_out1;
wire [127:0] mix_out1;
wire [127:0] round_key_1 = expanded_key[1279:1152];
wire [127:0] state_1;
Sub_Bytes#(.N(128)) sub_bytes_1(
    .data_in(state_0),
    .data_out(sub_out1)
);
Shift_Rows shift_rows_1(
    .data_in(sub_out1),
    .data_out(shift_out1)
);
Mix_Columns mix_columns_1(
    .data_in(shift_out1),
    .data_out(mix_out1)
);
Add_Round_Key add_round_key_1(
    .data_in(mix_out1),
    .round_key(round_key_1),
    .data_out(state_1)
);

//Round 2

wire [127:0] sub_out2;
wire [127:0] shift_out2;
wire [127:0] mix_out2;
wire [127:0] round_key_2 = expanded_key[1151:1024];
wire [127:0] state_2;
Sub_Bytes#(.N(128)) sub_bytes_2(
    .data_in(state_1),
    .data_out(sub_out2)
);
Shift_Rows shift_rows_2(
    .data_in(sub_out2),
    .data_out(shift_out2)
);
Mix_Columns mix_columns_2(
    .data_in(shift_out2),
    .data_out(mix_out2)
);
Add_Round_Key add_round_key_2(
    .data_in(mix_out2),
    .round_key(round_key_2),
    .data_out(state_2)
);      

//Round 3   
wire [127:0] sub_out3;
wire [127:0] shift_out3;
wire [127:0] mix_out3;
wire [127:0] round_key_3 = expanded_key[1023:896];
wire [127:0] state_3;  
Sub_Bytes#(.N(128)) sub_bytes_3(
    .data_in(state_2),
    .data_out(sub_out3)
);
Shift_Rows shift_rows_3(
    .data_in(sub_out3),
    .data_out(shift_out3)
);
Mix_Columns mix_columns_3(
    .data_in(shift_out3),
    .data_out(mix_out3)
);
Add_Round_Key add_round_key_3(
    .data_in(mix_out3),
    .round_key(round_key_3),
    .data_out(state_3)
);

//Round 4

wire [127:0] sub_out4;
wire [127:0] shift_out4;
wire [127:0] mix_out4;
wire [127:0] round_key_4 = expanded_key[895:768];
wire [127:0] state_4;
Sub_Bytes#(.N(128)) sub_bytes_4(
    .data_in(state_3),
    .data_out(sub_out4)
);
Shift_Rows shift_rows_4(
    .data_in(sub_out4),
    .data_out(shift_out4)
);
Mix_Columns mix_columns_4(
    .data_in(shift_out4),
    .data_out(mix_out4)
);
Add_Round_Key add_round_key_4(
    .data_in(mix_out4),
    .round_key(round_key_4),
    .data_out(state_4)
);

//Round 5

wire [127:0] sub_out5;
wire [127:0] shift_out5;
wire [127:0] mix_out5;
wire [127:0] round_key_5 = expanded_key[767:640];
wire [127:0] state_5;
Sub_Bytes#(.N(128)) sub_bytes_5(
    .data_in(state_4),
    .data_out(sub_out5)
);
Shift_Rows shift_rows_5(
    .data_in(sub_out5),
    .data_out(shift_out5    )
);
Mix_Columns mix_columns_5(
    .data_in(shift_out5),
    .data_out(mix_out5)
);
Add_Round_Key add_round_key_5(
    .data_in(mix_out5),
    .round_key(round_key_5),
    .data_out(state_5)
);

//Round 6

wire [127:0] sub_out6;
wire [127:0] shift_out6;
wire [127:0] mix_out6;
wire [127:0] round_key_6 = expanded_key[639:512];
wire [127:0] state_6;
Sub_Bytes#(.N(128)) sub_bytes_6(
    .data_in(state_5),
    .data_out(sub_out6)
);
Shift_Rows shift_rows_6(
    .data_in(sub_out6),
    .data_out(shift_out6)
);
Mix_Columns mix_columns_6(
    .data_in(shift_out6),
    .data_out(mix_out6)
);
Add_Round_Key add_round_key_6(
    .data_in(mix_out6),
    .round_key(round_key_6),
    .data_out(state_6)
);

//Round 7

wire [127:0] sub_out7;
wire [127:0] shift_out7;
wire [127:0] mix_out7;
wire [127:0] round_key_7 = expanded_key[511:384];
wire [127:0] state_7;
Sub_Bytes#(.N(128)) sub_bytes_7(
    .data_in(state_6),
    .data_out(sub_out7)
);
Shift_Rows shift_rows_7(
    .data_in(sub_out7),
    .data_out(shift_out7)
);
Mix_Columns mix_columns_7(
    .data_in(shift_out7),
    .data_out(mix_out7)
);
Add_Round_Key add_round_key_7(
    .data_in(mix_out7),
    .round_key(round_key_7),
    .data_out(state_7)
);


//Round 8

wire [127:0] sub_out8;
wire [127:0] shift_out8;
wire [127:0] mix_out8;
wire [127:0] round_key_8 = expanded_key[383:256];
wire [127:0] state_8;
Sub_Bytes#(.N(128)) sub_bytes_8(
    .data_in(state_7),
    .data_out(sub_out8)
);
Shift_Rows shift_rows_8(
    .data_in(sub_out8),
    .data_out(shift_out8)
);
Mix_Columns mix_columns_8(
    .data_in(shift_out8),
    .data_out(mix_out8)
);
Add_Round_Key add_round_key_8(
    .data_in(mix_out8),
    .round_key(round_key_8),
    .data_out(state_8)
); 

//Round 9

wire [127:0] sub_out9;
wire [127:0] shift_out9;
wire [127:0] mix_out9;
wire [127:0] round_key_9 = expanded_key[255:128];
wire [127:0] state_9;
Sub_Bytes#(.N(128)) sub_bytes_9(
    .data_in(state_8),
    .data_out(sub_out9)
);
Shift_Rows shift_rows_9(
    .data_in(sub_out9),
    .data_out(shift_out9)
);
Mix_Columns mix_columns_9(
    .data_in(shift_out9),
    .data_out(mix_out9)
);
Add_Round_Key add_round_key_9(
    .data_in(mix_out9),
    .round_key(round_key_9),
    .data_out(state_9)
);

//Final Round
wire [127:0] sub_out10;
wire [127:0] shift_out10;
wire [127:0] round_key_10 = expanded_key[127:0];
wire [127:0] state_10;
Sub_Bytes#(.N(128)) sub_bytes_10(
    .data_in(state_9),
    .data_out(sub_out10)
);
Shift_Rows shift_rows_10(
    .data_in(sub_out10),
    .data_out(shift_out10)
);
Add_Round_Key add_round_key_10(
    .data_in(shift_out10),
    .round_key(round_key_10),
    .data_out(ciphertext)
);

endmodule