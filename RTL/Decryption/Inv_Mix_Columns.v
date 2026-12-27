module Inv_Mix_Columns(
    input wire [127:0] data_in,
    output wire [127:0] data_out
);
/*
    This module implements the Inverse Mix Columns transformation used in the AES decryption process.
    It takes a 128-bit input data_in and produces a 128-bit output data_out by performing the
    Inverse Mix Columns operation on the state matrix according to the AES specification.

    The Inverse Mix Columns operation involves multiplying each column of the state matrix by a fixed
    polynomial in GF(2^8). The multiplication is performed using the following matrix:

        | 0E 0B 0D 09 |
        | 09 0E 0B 0D |
        | 0D 09 0E 0B |
        | 0B 0D 09 0E |

    Each byte in the column is multiplied by the corresponding coefficient in the matrix, and the results
    are combined using XOR operations to produce the new column values.
*/
function [7:0] mul2;

    input [7:0] a;
    begin
        mul2 = {a[6:0], 1'b0} ^ (a[7] ? 8'h1B : 8'h00);
    end

endfunction

function [7:0] mul3;

    input [7:0] a;
    begin
        mul3 = mul2(a)^a;
    end

endfunction

function [7:0] mul8;

    input [7:0] a;
    begin
        mul8 = mul2(mul2(mul2(a)));
    end
endfunction

function [7:0] mul09;

    input [7:0] a;
    begin
        mul09 = mul8(a)^a;
    end
endfunction

function [7:0] mul0B;

    input [7:0] a;
    begin
        mul0B = mul8(a)^mul3(a);
    end
endfunction

function [7:0] mul0D;

    input [7:0] a;
    begin
        mul0D = mul8(a)^mul3(mul3(a));
    end
endfunction

function [7:0] mul0E;

    input [7:0] a;
    begin
        mul0E = mul8(a)^mul2(mul3(a));
    end
endfunction

assign data_out = {mul0E(data_in[127:120])^mul0B(data_in[119:112])^mul0D(data_in[111:104])^mul09(data_in[103:96]),
                   mul09(data_in[127:120])^mul0E(data_in[119:112])^mul0B(data_in[111:104])^mul0D(data_in[103:96]),
                   mul0D(data_in[127:120])^mul09(data_in[119:112])^mul0E(data_in[111:104])^mul0B(data_in[103:96]),
                   mul0B(data_in[127:120])^mul0D(data_in[119:112])^mul09(data_in[111:104])^mul0E(data_in[103:96]),
                   mul0E(data_in[95:88])^mul0B(data_in[87:80])^mul0D(data_in[79:72])^mul09(data_in[71:64]),
                   mul09(data_in[95:88])^mul0E(data_in[87:80])^mul0B(data_in[79:72])^mul0D(data_in[71:64]),
                   mul0D(data_in[95:88])^mul09(data_in[87:80])^mul0E(data_in[79:72])^mul0B(data_in[71:64]),
                   mul0B(data_in[95:88])^mul0D(data_in[87:80])^mul09(data_in[79:72])^mul0E(data_in[71:64]),
                   mul0E(data_in[63:56])^mul0B(data_in[55:48])^mul0D(data_in[47:40])^mul09(data_in[39:32]),
                   mul09(data_in[63:56])^mul0E(data_in[55:48])^mul0B(data_in[47:40])^mul0D(data_in[39:32]),
                   mul0D(data_in[63:56])^mul09(data_in[55:48])^mul0E(data_in[47:40])^mul0B(data_in[39:32]),
                   mul0B(data_in[63:56])^mul0D(data_in[55:48])^mul09(data_in[47:40])^mul0E(data_in[39:32]),
                   mul0E(data_in[31:24])^mul0B(data_in[23:16])^mul0D(data_in[15:8])^mul09(data_in[7:0]),
                   mul09(data_in[31:24])^mul0E(data_in[23:16])^mul0B(data_in[15:8])^mul0D(data_in[7:0]),
                   mul0D(data_in[31:24])^mul09(data_in[23:16])^mul0E(data_in[15:8])^mul0B(data_in[7:0]),
                   mul0B(data_in[31:24])^mul0D(data_in[23:16])^mul09(data_in[15:8])^mul0E(data_in[7:0])};

endmodule