
`timescale 1ns/1ps

module tb_sync_fifo_sv;

    // PARAMETERS
    localparam int DATA_WIDTH = 8;
    localparam int DEPTH = 8;

    // INPUT SIGNALS
    logic clk;
    logic rst_n;
    logic wr_en;
    logic rd_en;
    logic [DATA_WIDTH-1:0] din;

    // OUTPUT SIGNALS
    logic [DATA_WIDTH-1:0] dout;
    logic full;
    logic empty;
    logic [3:0] count;

    // VERIFICATION VARIABLES
    int errors = 0;
    logic [DATA_WIDTH-1:0] expected;

    // REFERENCE MODEL
    logic [DATA_WIDTH-1:0] expected_queue[$];

    // DUT INSTANTIATION
    sync_fifo_sv #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) DUT (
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


    // CHECK FIFO STATUS
    task automatic check_status(input int expected_count);

        begin
            if (count !== expected_count ||
                full !== (expected_count == DEPTH) ||
                empty !== (expected_count == 0)) begin

                $error("STATUS ERROR: COUNT=%0d EXPECTED=%0d FULL=%b EMPTY=%b",
                       count, expected_count, full, empty);

                errors++;

            end
        end

    endtask


    // WRITE TASK
    task automatic write_data(input logic [7:0] data);

        bit accepted;

        begin
            @(negedge clk);

            accepted = !full;

            din = data;
            wr_en = 1;
            rd_en = 0;

            // Update reference model only for accepted write
            if (accepted)
                expected_queue.push_back(data);

            @(posedge clk);
            #1;

            check_status(expected_queue.size());

            if (accepted)
                $display("WRITE PASS: DATA=%h COUNT=%0d",
                         data, count);
            else
                $display("WRITE BLOCKED: FIFO FULL");

            @(negedge clk);
            wr_en = 0;

        end

    endtask


    // READ TASK
    task automatic read_data;

        begin
            @(negedge clk);

            rd_en = 1;
            wr_en = 0;

            if (expected_queue.size() != 0) begin

                expected = expected_queue.pop_front();

                @(posedge clk);
                #1;

                if (dout !== expected) begin

                    $error("READ FAIL: GOT=%h EXPECTED=%h",
                           dout, expected);

                    errors++;

                end

                else begin

                    $display("READ PASS: DATA=%h COUNT=%0d",
                             dout, count);

                end

                check_status(expected_queue.size());

            end

            else begin

                @(posedge clk);
                #1;

                if (count !== 0 || !empty) begin
                    $error("UNDERFLOW PROTECTION FAILED");
                    errors++;
                end
                else begin
                    $display("READ BLOCKED: FIFO EMPTY");
                end

                check_status(0);

            end

            @(negedge clk);
            rd_en = 0;

        end

    endtask


    // SIMULTANEOUS READ AND WRITE TASK
    task automatic simultaneous_operation(
        input logic [7:0] new_data
    );

        logic [7:0] old_data;

        begin
            @(negedge clk);

            if (expected_queue.size() == 0 ||
                expected_queue.size() == DEPTH) begin

                $fatal(1,"SIMULTANEOUS TEST REQUIRES FIFO COUNT 1 TO 7");

            end

            old_data = expected_queue.pop_front();
            expected_queue.push_back(new_data);

            din = new_data;
            wr_en = 1;
            rd_en = 1;

            @(posedge clk);
            #1;

            if (dout !== old_data) begin

                $error("SIMULTANEOUS READ ERROR: GOT=%h EXPECTED=%h",
                       dout, old_data);

                errors++;

            end

            else begin

                $display("SIMULTANEOUS PASS: READ=%h WRITE=%h",
                         dout, new_data);

            end

            check_status(expected_queue.size());

            @(negedge clk);
            wr_en = 0;
            rd_en = 0;

        end

    endtask


    // MAIN TEST SEQUENCE
    initial begin

        $dumpfile("fifo_sv.vcd");
        $dumpvars(0, tb_sync_fifo_sv);

        // INITIALIZATION
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        din = 0;

        expected_queue.delete();

        $display("\n==============================");
        $display("SYNCHRONOUS FIFO VERIFICATION");
        $display("==============================");


        // TEST 1: RESET
        $display("\nTEST 1: RESET");

        repeat(2) @(posedge clk);

        @(negedge clk);
        rst_n = 1;

        @(posedge clk);
        #1;

        check_status(0);

        if (count == 0 && empty)
            $display("RESET PASS");
        else
            errors++;


        // TEST 2: WRITE DATA
        $display("\nTEST 2: WRITE OPERATION");

        for (int i = 0; i < DEPTH; i++)
            write_data(8'hA0 + i);


        // TEST 3: FULL FLAG
        $display("\nTEST 3: FULL FLAG");

        if (full && count == DEPTH)
            $display("FULL FLAG PASS");
        else begin
            $error("FULL FLAG FAILED");
            errors++;
        end


        // TEST 4: OVERFLOW
        $display("\nTEST 4: OVERFLOW PROTECTION");

        write_data(8'hFF);

        check_status(DEPTH);


        // TEST 5: READ DATA
        $display("\nTEST 5: READ OPERATION");

        for (int i = 0; i < DEPTH; i++)
            read_data();


        // TEST 6: EMPTY FLAG
        $display("\nTEST 6: EMPTY FLAG");

        if (empty && count == 0)
            $display("EMPTY FLAG PASS");
        else begin
            $error("EMPTY FLAG FAILED");
            errors++;
        end


        // TEST 7: UNDERFLOW
        $display("\nTEST 7: UNDERFLOW PROTECTION");

        read_data();


        // TEST 8: POINTER WRAP-AROUND
        $display("\nTEST 8: POINTER WRAP-AROUND");

        for (int i = 0; i < 6; i++)
            write_data(8'h20 + i);

        for (int i = 0; i < 6; i++)
            read_data();

        for (int i = 0; i < 5; i++)
            write_data(8'h30 + i);

        for (int i = 0; i < 5; i++)
            read_data();


        // TEST 9: SIMULTANEOUS READ AND WRITE
        $display("\nTEST 9: SIMULTANEOUS READ/WRITE");

        write_data(8'h55);

        simultaneous_operation(8'h66);

        read_data();


        // FINAL VERIFICATION
        $display("\n==============================");

        if (errors == 0) begin

            $display("ALL SYSTEMVERILOG FIFO TESTS PASSED");

        end

        else begin

            $display("FIFO TEST FAILED: %0d ERRORS", errors);

        end

        $display("==============================");

        $finish;

    end

endmodule

