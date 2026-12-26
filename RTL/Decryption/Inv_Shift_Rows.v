module Inv_Shift_Rows(
    input wire [127:0] data_in,
    output wire [127:0] data_out
);
/*
    This module implements the Inverse Shift Rows transformation used in the AES decryption process.
    It takes a 128-bit input data_in and produces a 128-bit output data_out by shifting the
    rows of the state matrix according to the AES specification.

    The Inverse Shift Rows operation involves cyclically shifting the bytes in each row of the state
    matrix to the right. The first row is not shifted, the second row is shifted by one byte,
    the third row is shifted by two bytes, and the fourth row is shifted by three bytes.
*/
assign data_out[127:0] = {data_in[127:120], data_in[23:16], data_in[79:72], data_in[7:0],
                            data_in[95:88], data_in[39:32], data_in[23:16], data_in[7:0],
                            data_in[63:56], data_in[119:112], data_in[15:8], data_in[71:64],
                            data_in[31:24], data_in[87:80], data_in[15:8], data_in[55:48]};
endmodule