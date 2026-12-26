module Mix_Columns(
    input wire [127:0] data_in,
    output wire [127:0] data_out
);
/*
    This module implements the Mix Columns transformation used in the AES encryption process.
    It takes a 128-bit input data_in and produces a 128-bit output data_out by applying the
    Mix Columns operation on each of the four columns of the state matrix.

    The Mix Columns operation involves multiplying each column of the state matrix by a fixed
    polynomial in GF(2^8). The multiplication is performed using the following transformation:

    | 02 03 01 01 |   | s0,c |
    | 01 02 03 01 | * | s1,c |
    | 01 01 02 03 |   | s2,c |
    | 03 01 01 02 |   | s3,c |

    where s0,c, s1,c, s2,c, and s3,c are the bytes of the c-th column of the state matrix.
*/

function [7:0] mul2;

    input [7:0] a;
    begin
        mul2 = {a[6:0], 1'b0} ^ (a[7] ? 8'h1B : 8'h00);
    end

endfunction

function [7:0] mul3;

    input [7:0] b;
    begin
        mul3 = mul2(b)^b;
    end

endfunction


assign data_out = {mul2(data_in[127:120])^mul3(data_in[119:112])^data_in[111:104]^data_in[103:96],
                   data_in[127:120]^mul2(data_in[119:112])^mul3(data_in[111:104])^data_in[103:96],
                   data_in[127:120]^data_in[119:112]^mul2(data_in[111:104])^mul3(data_in[103:96]),
                   mul3(data_in[127:120])^data_in[119:112]^data_in[111:104]^mul2(data_in[103:96]),
                   mul2(data_in[95:88])^mul3(data_in[87:80])^data_in[79:72]^data_in[71:64],
                   data_in[95:88]^mul2(data_in[87:80])^mul3(data_in[79:72])^data_in[71:64],
                   data_in[95:88]^data_in[87:80]^mul2(data_in[79:72])^mul3(data_in[71:64]),
                   mul3(data_in[95:88])^data_in[87:80]^data_in[79:72]^mul2(data_in[71:64]),
                   mul2(data_in[63:56])^mul3(data_in[55:48])^data_in[47:40]^data_in[39:32],
                   data_in[63:56]^mul2(data_in[55:48])^mul3(data_in[47:40])^data_in[39:32],
                   data_in[63:56]^data_in[55:48]^mul2(data_in[47:40])^mul3(data_in[39:32]),
                   mul3(data_in[63:56])^data_in[55:48]^data_in[47:40]^mul2(data_in[39:32]),
                   mul2(data_in[31:24])^mul3(data_in[23:16])^data_in[15:8]^data_in[7:0],
                   data_in[31:24]^mul2(data_in[23:16])^mul3(data_in[15:8])^data_in[7:0],
                   data_in[31:24]^data_in[23:16]^mul2(data_in[15:8])^mul3(data_in[7:0]),
                   mul3(data_in[31:24])^data_in[23:16]^data_in[15:8]^mul2(data_in[7:0])};

endmodule