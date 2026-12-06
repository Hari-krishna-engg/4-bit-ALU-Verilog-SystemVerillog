
`timescale 1ns/1ps

module tb_sync_fifo;

    // INPUT SIGNALS
    reg clk;
    reg rst_n;
    reg wr_en;
    reg rd_en;
    reg [7:0] din;

    // OUTPUT SIGNALS
    wire [7:0] dout;
    wire full;
    wire empty;
    wire [3:0] count;

    integer i;

    // DUT INSTANTIATION
    sync_fifo DUT (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .din(din),
        .dout(dout),
        .full(full),
        .empty(empty),
        .count(count)
    );

    // CLOCK GENERATION
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // WRITE TASK
    task write_data;
        input [7:0] data;
        begin
            @(negedge clk);
            din = data;
            wr_en = 1;
            rd_en = 0;

            @(posedge clk);
            #1;

            $display("WRITE: DATA=%h COUNT=%d FULL=%b",
                      din, count, full);

            @(negedge clk);
            wr_en = 0;
        end
    endtask

    // READ TASK
    task read_data;
        input [7:0] expected;
        begin
            @(negedge clk);
            rd_en = 1;
            wr_en = 0;

            @(posedge clk);
            #1;

            if (dout !== expected) begin
                $display("READ FAIL: GOT=%h EXPECTED=%h",
                          dout, expected);
                $fatal(1, "FIFO DATA MISMATCH");
            end
            else begin
                $display("READ PASS: DATA=%h COUNT=%d",
                          dout, count);
            end

            @(negedge clk);
            rd_en = 0;
        end
    endtask

    // MAIN TEST
    initial begin

        $dumpfile("fifo.vcd");
        $dumpvars(0, tb_sync_fifo);

        // INITIALIZATION
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        din = 0;

        // TEST 1: RESET
        repeat(2) @(posedge clk);

        @(negedge clk);
        rst_n = 1;

        #1;

        if (empty && count == 0)
            $display("TEST 1 PASS: RESET");
        else
            $fatal(1, "RESET FAILED");

        // TEST 2: WRITE 8 DATA VALUES
        $display("\nTEST 2: FIFO WRITE");

        for (i = 0; i < 8; i = i + 1)
            write_data(8'hA0 + i);

        // TEST 3: FULL FLAG
        if (full && count == 8)
            $display("TEST 3 PASS: FULL FLAG");
        else
            $fatal(1, "FULL FLAG FAILED");

        // TEST 4: OVERFLOW
        $display("\nTEST 4: OVERFLOW TEST");

        @(negedge clk);
        din = 8'hFF;
        wr_en = 1;

        @(posedge clk);
        #1;

        if (count == 8 && full)
            $display("TEST 4 PASS: OVERFLOW PROTECTION");
        else
            $fatal(1, "OVERFLOW FAILED");

        @(negedge clk);
        wr_en = 0;

        // TEST 5: READ 8 DATA VALUES
        $display("\nTEST 5: FIFO READ");

        for (i = 0; i < 8; i = i + 1)
            read_data(8'hA0 + i);

        // TEST 6: EMPTY FLAG
        if (empty && count == 0)
            $display("TEST 6 PASS: EMPTY FLAG");
        else
            $fatal(1, "EMPTY FLAG FAILED");

        // TEST 7: UNDERFLOW
        $display("\nTEST 7: UNDERFLOW TEST");

        @(negedge clk);
        rd_en = 1;

        @(posedge clk);
        #1;

        if (empty && count == 0)
            $display("TEST 7 PASS: UNDERFLOW PROTECTION");
        else
            $fatal(1, "UNDERFLOW FAILED");

        @(negedge clk);
        rd_en = 0;

        // TEST 8: POINTER WRAP-AROUND
        $display("\nTEST 8: POINTER WRAP-AROUND");

        // Move pointers to location 6
        for (i = 0; i < 6; i = i + 1)
            write_data(8'h20 + i);

        for (i = 0; i < 6; i = i + 1)
            read_data(8'h20 + i);

        // Continue through locations 6, 7, 0, 1, 2
        for (i = 0; i < 5; i = i + 1)
            write_data(8'h30 + i);

        for (i = 0; i < 5; i = i + 1)
            read_data(8'h30 + i);

        // TEST 9: SIMULTANEOUS READ AND WRITE
        $display("\nTEST 9: SIMULTANEOUS READ/WRITE");

        write_data(8'h55);

        @(negedge clk);
        din = 8'h66;
        wr_en = 1;
        rd_en = 1;

        @(posedge clk);
        #1;

        if (dout == 8'h55 && count == 1)
            $display("TEST 9 PASS: SIMULTANEOUS OPERATION");
        else
            $fatal(1, "SIMULTANEOUS OPERATION FAILED");

        @(negedge clk);
        wr_en = 0;
        rd_en = 0;

        read_data(8'h66);

        // FINAL RESULT
        $display("\n================================");
        $display("ALL FIFO TESTS PASSED");
        $display("================================");

        $finish;

    end

endmodule
