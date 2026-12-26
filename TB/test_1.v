
`timescale 1ns / 1ps

module test_1;

    reg  [127:0] plaintext;
    reg  [127:0] key;
    wire [127:0] ciphertext;

    integer passed;
    integer failed;

    AES_Encryption_Top aes_inst (
        .plaintext(plaintext),
        .key(key),
        .ciphertext(ciphertext)
    );

    // Test task
    task run_test;
        input [127:0] test_plaintext;
        input [127:0] test_key;
        input [127:0] expected_ciphertext;

        begin
            plaintext = test_plaintext;
            key = test_key;

            #10;

            if (ciphertext !== expected_ciphertext) begin
                $display("--------------------------------");
                $display("TEST FAILED");
                $display("Plaintext : %032h", plaintext);
                $display("Key       : %032h", key);
                $display("Expected  : %032h", expected_ciphertext);
                $display("Actual    : %032h", ciphertext);
                $display("--------------------------------");
                failed = failed + 1;
            end
            else begin
                $display("TEST PASSED");
                $display("Ciphertext: %032h", ciphertext);
                passed = passed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("AES_128.vcd");
        $dumpvars(0, test_1);

        passed = 0;
        failed = 0;

        // Test 1: NIST AES-128 vector
        run_test(
            128'h00112233445566778899AABBCCDDEEFF,
            128'h000102030405060708090A0B0C0D0E0F,
            128'h69C4E0D86A7B0430D8CDB78070B4C55A
        );

        // Test 2: AES known-answer vector
        run_test(
            128'h3243F6A8885A308D313198A2E0370734,
            128'h2B7E151628AED2A6ABF7158809CF4F3C,
            128'h3925841D02DC09FBDC118597196A0B32
        );

        // Test 3: All-zero plaintext and key
        run_test(
            128'h00000000000000000000000000000000,
            128'h00000000000000000000000000000000,
            128'h66E94BD4EF8A2C3B884CFA59CA342B2E
        );

        // Final report
        $display("\n========== AES VERIFICATION ==========");
        $display("Total Tests : %0d", passed + failed);
        $display("Passed      : %0d", passed);
        $display("Failed      : %0d", failed);
        $display("======================================");

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $display("VERIFICATION FAILED");

        $finish;

    end

endmodule
