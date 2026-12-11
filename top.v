module fifo_top(
    input clk,rst,
    rd_enable,wrt_enable,
    [15:0] wrt_data,
    output full,empty,
    [15:0] rd_data
);

    wire [4:0] rd_ptr;
    wire [4:0] wrt_ptr;

    wire wrt_enable_fifo = wrt_enable & ~full;
    wire rd_enable_fifo = rd_enable & ~empty;
        
    memory fifo_mem(.clk(clk), .rst(rst),
                        .wrt_enable(wrt_enable_fifo), .rd_enable(rd_enable_fifo),
                        .wrt_ptr(wrt_ptr), .rd_ptr(rd_ptr),
                        .wrt_data(wr_data),
                        .rd_data(rd_data));
                             
    write wrt_logic(.clk(clk), .rst(rst),
                        .wrt_enable(wrt_enable), .rd_ptr(rd_ptr),
                        .full(full), .wrt_ptr(wrt_ptr));
                             
    read rd_logic (.clk(clk), .rst(rst),
                        .rd_enable(rd_enable), .wrt_ptr(wrt_ptr),
                        .empty(empty), .rd_ptr(rd_ptr));
                                            

endmodule