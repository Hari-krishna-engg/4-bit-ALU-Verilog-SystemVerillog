
module sync_fifo_sv #(
    parameter int DATA_WIDTH = 8,
    parameter int DEPTH = 8,
    parameter int ADDR_WIDTH = $clog2(DEPTH),
    parameter int COUNT_WIDTH = $clog2(DEPTH + 1)
)(
    input  logic clk,
    input  logic rst_n,

    input  logic wr_en,
    input  logic rd_en,

    input  logic [DATA_WIDTH-1:0] din,

    output logic [DATA_WIDTH-1:0] dout,

    output logic full,
    output logic empty,

    output logic [COUNT_WIDTH-1:0] count
);

    // FIFO MEMORY
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // READ AND WRITE POINTERS
    logic [ADDR_WIDTH-1:0] wr_ptr;
    logic [ADDR_WIDTH-1:0] rd_ptr;

    // INTERNAL CONTROL SIGNALS
    logic do_write;
    logic do_read;

    // STATUS FLAGS
    assign full  = (count == DEPTH);
    assign empty = (count == 0);

    // ACCEPTED READ AND WRITE OPERATIONS
    assign do_write = wr_en && !full;
    assign do_read  = rd_en && !empty;


    // SEQUENTIAL FIFO LOGIC
    always_ff @(posedge clk) begin

        if (!rst_n) begin

            wr_ptr <= '0;
            rd_ptr <= '0;
            count  <= '0;
            dout   <= '0;

        end

        else begin

            // WRITE OPERATION
            if (do_write) begin

                mem[wr_ptr] <= din;

                // WRITE POINTER WRAP-AROUND
                if (wr_ptr == DEPTH-1)
                    wr_ptr <= '0;
                else
                    wr_ptr <= wr_ptr + 1'b1;

            end


            // READ OPERATION
            if (do_read) begin

                dout <= mem[rd_ptr];

                // READ POINTER WRAP-AROUND
                if (rd_ptr == DEPTH-1)
                    rd_ptr <= '0;
                else
                    rd_ptr <= rd_ptr + 1'b1;

            end


            // FIFO OCCUPANCY COUNTER
            case ({do_write, do_read})

                2'b10: begin
                    count <= count + 1'b1;
                end

                2'b01: begin
                    count <= count - 1'b1;
                end

                2'b11: begin
                    count <= count;
                end

                default: begin
                    count <= count;
                end

            endcase

        end

    end

endmodule

