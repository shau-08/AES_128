module Key_Expansion(
    input wire [127:0] key_in,
    output wire [1407:0] key_out

);
/* 
    This module implements the AES key expansion process. It takes a 128-bit input key (key_in)
    and generates a 1408-bit expanded key (key_out) for use in the AES encryption rounds.

    The key expansion process involves applying the g_function to specific parts of the key,
    performing XOR operations, and generating new round keys based on the previous keys.
*/

wire [31:0] temp_key1;
wire [31:0] temp_key2;
wire [31:0] temp_key3;
wire [31:0] temp_key4;
wire [31:0] temp_key5;
wire [31:0] temp_key6;
wire [31:0] temp_key7;
wire [31:0] temp_key8;
wire [31:0] temp_key9;
wire [31:0] temp_key10;

assign key_out[1407:1280] = key_in[127:0];


g_function #(8'h01) g1(.data_in(key_in[31:0]), .data_out(temp_key1));

assign key_out[1279:1248] = key_in[127:96] ^ temp_key1;
assign key_out[1247:1216] = key_out[1279:1248] ^ key_in[95:64];
assign key_out[1215:1184] = key_out[1247:1216] ^ key_in[63:32];
assign key_out[1183:1152] = key_out[1215:1184] ^ key_in[31:0];

g_function #(8'h02) g2(.data_in(key_out[1183:1152]), .data_out(temp_key2)); 

assign key_out[1151:1120] = key_out[1279:1248] ^ temp_key2;
assign key_out[1119:1088] = key_out[1151:1120] ^ key_out[1247:1216];
assign key_out[1087:1056] = key_out[1119:1088] ^ key_out[1215:1184];
assign key_out[1055:1024] = key_out[1087:1056] ^ key_out[1183:1152];

g_function #(8'h04) g3(.data_in(key_out[1055:1024]), .data_out(temp_key3));

assign key_out[1023:992] = key_out[1151:1120] ^ temp_key3;
assign key_out[991:960] = key_out[1023:992] ^ key_out[1119:1088];
assign key_out[959:928] = key_out[991:960] ^ key_out[1087:1056];
assign key_out[927:896] = key_out[959:928] ^ key_out[1055:1024];

g_function #(8'h08) g4(.data_in(key_out[927:896]), .data_out(temp_key4));

assign key_out[895:864] = key_out[1023:992] ^ temp_key4;
assign key_out[863:832] = key_out[895:864] ^ key_out[991:960];
assign key_out[831:800] = key_out[863:832] ^ key_out[959:928];
assign key_out[799:768] = key_out[831:800] ^ key_out[927:896];

g_function #(8'h10) g5(.data_in(key_out[799:768]), .data_out(temp_key5));

assign key_out[767:736] = key_out[895:864] ^ temp_key5;
assign key_out[735:704] = key_out[767:736] ^ key_out[863:832];
assign key_out[703:672] = key_out[735:704] ^ key_out[831:800];
assign key_out[671:640] = key_out[703:672] ^ key_out[799:768];

g_function #(8'h20) g6(.data_in(key_out[671:640]), .data_out(temp_key6));

assign key_out[639:608] = key_out[767:736] ^ temp_key6;
assign key_out[607:576] = key_out[639:608] ^ key_out[735:704];
assign key_out[575:544] = key_out[607:576] ^ key_out[703:672];
assign key_out[543:512] = key_out[575:544] ^ key_out[671:640];

g_function #(8'h40) g7(.data_in(key_out[543:512]), .data_out(temp_key7));

assign key_out[511:480] = key_out[639:608] ^ temp_key7;
assign key_out[479:448] = key_out[511:480] ^ key_out[607:576];
assign key_out[447:416] = key_out[479:448] ^ key_out[575:544];
assign key_out[415:384] = key_out[447:416] ^ key_out[543:512];

g_function #(8'h80) g8(.data_in(key_out[415:384]), .data_out(temp_key8));

assign key_out[383:352] = key_out[511:480] ^ temp_key8;
assign key_out[351:320] = key_out[383:352] ^ key_out[479:448];
assign key_out[319:288] = key_out[351:320] ^ key_out[447:416];
assign key_out[287:256] = key_out[319:288] ^ key_out[415:384];

g_function #(8'h1B) g9(.data_in(key_out[287:256]), .data_out(temp_key9));

assign key_out[255:224] = key_out[383:352] ^ temp_key9;
assign key_out[223:192] = key_out[255:224] ^ key_out[351:320];
assign key_out[191:160] = key_out[223:192] ^ key_out[319:288];
assign key_out[159:128] = key_out[191:160] ^ key_out[287:256]; 

g_function #(8'h36) g10(.data_in(key_out[159:128]), .data_out(temp_key10));

assign key_out[127:96] = key_out[255:224] ^ temp_key10;
assign key_out[95:64] = key_out[127:96] ^ key_out[223:192];
assign key_out[63:32] = key_out[95:64] ^ key_out[191:160];
assign key_out[31:0] = key_out[63:32] ^ key_out[159:128];


endmodule