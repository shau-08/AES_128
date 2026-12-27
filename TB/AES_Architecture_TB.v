
`timescale 1ns / 1ps

module AES_Architecture_TB;

    reg  [127:0] plaintext_in;
    reg  [127:0] ciphertext_in;
    reg  [127:0] key;

    wire [127:0] encrypted_data;
    wire [127:0] decrypted_data;

    integer pass_count = 0;
    integer fail_count = 0;

    // Encryption architecture
    AES_Encryption_Top encryption_inst (
        .plaintext(plaintext_in),
        .key(key),
        .ciphertext(encrypted_data)
    );

    // Decryption architecture
    AES_Decryption_Top decryption_inst (
        .ciphertext(ciphertext_in),
        .key(key),
        .plaintext(decrypted_data)
    );

    task run_test;
        input [127:0] test_plaintext;
        input [127:0] test_key;
        input [127:0] expected_ciphertext;

        begin
            // --------------------------------
            // Test 1: Encryption
            // --------------------------------

            plaintext_in = test_plaintext;
            key = test_key;

            #10;

            if (encrypted_data !== expected_ciphertext) begin
                $display("ENCRYPTION FAIL");
                $display("Expected : %h", expected_ciphertext);
                $display("Got      : %h", encrypted_data);
                fail_count = fail_count + 1;
            end
            else begin
                $display("ENCRYPTION PASS");
                pass_count = pass_count + 1;
            end

            // --------------------------------
            // Test 2: Decryption
            // --------------------------------

            ciphertext_in = expected_ciphertext;

            #10;

            if (decrypted_data !== test_plaintext) begin
                $display("DECRYPTION FAIL");
                $display("Expected : %h", test_plaintext);
                $display("Got      : %h", decrypted_data);
                fail_count = fail_count + 1;
            end
            else begin
                $display("DECRYPTION PASS");
                pass_count = pass_count + 1;
            end

            // --------------------------------
            // Test 3: Round-trip
            // --------------------------------

            ciphertext_in = encrypted_data;

            #10;

            if (decrypted_data !== test_plaintext) begin
                $display("ROUND-TRIP FAIL");
                $display("Expected : %h", test_plaintext);
                $display("Got      : %h", decrypted_data);
                fail_count = fail_count + 1;
            end
            else begin
                $display("ROUND-TRIP PASS");
                pass_count = pass_count + 1;
            end

            $display("----------------------------------");

        end
    endtask


    initial begin

        plaintext_in = 128'b0;
        ciphertext_in = 128'b0;
        key = 128'b0;

        // Test Vector 1
        run_test(
            128'h00112233445566778899AABBCCDDEEFF,
            128'h000102030405060708090A0B0C0D0E0F,
            128'h69C4E0D86A7B0430D8CDB78070B4C55A
        );

        // Test Vector 2
        run_test(
            128'h3243F6A8885A308D313198A2E0370734,
            128'h2B7E151628AED2A6ABF7158809CF4F3C,
            128'h3925841D02DC09FBDC118597196A0B32
        );

        // Test Vector 3
        run_test(
            128'h00000000000000000000000000000000,
            128'h00000000000000000000000000000000,
            128'h66E94BD4EF8A2C3B884CFA59CA342B2E
        );

        // Final report
        $display("\n========== FINAL TEST REPORT ==========");
        $display("Total Tests Passed : %0d", pass_count);
        $display("Total Tests Failed : %0d", fail_count);

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $display("=======================================");

        $finish;

    end

endmodule
