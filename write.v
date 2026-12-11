module fifo_write(
    input clk,rst,wrt_enable,
    [4:0] rd_ptr,
    output reg [4:0] wrt_ptr,
    output reg full
);

    always @(posedge clk) begin
        if(rst) begin
            wrt_ptr <= 5'b0;
        end
        else begin
            if(wrt_enable & ~full) begin
                wrt_ptr <= wrt_ptr + 1'b1;
            end
        end
    end

    always @(posedge clk) begin
        if({~wrt_ptr[4],wrt_ptr[3:0]} == rd_ptr) begin
            full <= 1'b1;
        end
        else begin
            full <= 1'b0;
        end
    end

endmodule
