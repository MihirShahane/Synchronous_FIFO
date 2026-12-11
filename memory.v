module fifo_memory(
    input clk,rst,
    wrt_enable,rd_enable,
    [4:0] wrt_ptr,[4:0] rd_ptr,
    [15:0] wrt_data,
    output reg [15:0] rd_data
);

    reg [15:0] fifo [0:15];

    always @(posedge clk) begin
        if(wrt_enable) begin
            fifo[wrt_ptr[3:0]] <= wrt_data;
        end
    end

    always @(posedge clk) begin
        if(rst) begin
            rd_data <= 16'b0;
        end
        else begin
            if(rd_enable) begin
                rd_data <= fifo[rd_otr[3:0]];
            end
        end
    end

endmodule
