module Inv_Mix_Columns(
    input wire [127:0] data_in,
    output wire [127:0] data_out
);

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

function [7:0] mul9;

    input [7:0] a;
    begin
        mul9 = mul8(a)^a;
    end
endfunction

function [7:0] mul11;

    input [7:0] a;
    begin
        mul11 = mul8(a)^mul3(a);
    end
endfunction

function [7:0] mul13;

    input [7:0] a;
    begin
        mul13 = mul8(a)^mul3(mul3(a));
    end
endfunction

function [7:0] mul14;

    input [7:0] a;
    begin
        mul14 = mul8(a)^mul2(mul3(a));
    end
endfunction

assign data_out = {mul14(data_in[127:120])^mul11(data_in[119:112])^mul13(data_in[111:104])^mul9(data_in[103:96]),
                   mul9(data_in[127:120])^mul14(data_in[119:112])^mul11(data_in[111:104])^mul13(data_in[103:96]),
                   mul13(data_in[127:120])^mul9(data_in[119:112])^mul14(data_in[111:104])^mul11(data_in[103:96]),
                   mul11(data_in[127:120])^mul13(data_in[119:112])^mul9(data_in[111:104])^mul14(data_in[103:96]),
                   mul14(data_in[95:88])^mul11(data_in[87:80])^mul13(data_in[79:72])^mul9(data_in[71:64]),
                   mul9(data_in[95:88])^mul14(data_in[87:80])^mul11(data_in[79:72])^mul13(data_in[71:64]),
                   mul13(data_in[95:88])^mul9(data_in[87:80])^mul14(data_in[79:72])^mul11(data_in[71:64]),
                   mul11(data_in[95:88])^mul13(data_in[87:80])^mul9(data_in[79:72])^mul14(data_in[71:64]),
                   mul14(data_in[63:56])^mul11(data_in[55:48])^mul13(data_in[47:40])^mul9(data_in[39:32]),
                   mul9(data_in[63:56])^mul14(data_in[55:48])^mul11(data_in[47:40])^mul13(data_in[39:32]),
                   mul13(data_in[63:56])^mul9(data_in[55:48])^mul14(data_in[47:40])^mul11(data_in[39:32]),
                   mul11(data_in[63:56])^mul13(data_in[55:48])^mul9(data_in[47:40])^mul14(data_in[39:32]),
                   mul14(data_in[31:24])^mul11(data_in[23:16])^mul13(data_in[15:8])^mul9(data_in[7:0]),
                   mul9(data_in[31:24])^mul14(data_in[23:16])^mul11(data_in[15:8])^mul13(data_in[7:0]),
                   mul13(data_in[31:24])^mul9(data_in[23:16])^mul14(data_in[15:8])^mul11(data_in[7:0]),
                   mul11(data_in[31:24])^mul13(data_in[23:16])^mul9(data_in[15:8])^mul14(data_in[7:0])};

endmodule