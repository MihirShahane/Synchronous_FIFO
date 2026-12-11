module fifo_read(
    input clk,rst,rd_enable,
    [4:0] wrt_ptr,
    output reg [4:0] rd_ptr,
    output reg empty
);

    always @(posedge clk) begin
        if(rst) begin
            rd_ptr <= 5'b0;
        end
        else begin
            if(rd_enable & ~empty) begin
                rd_ptr <= rd_ptr + 1'b1;
            end
        end
    end

    always @(posedge clk) begin
        if(rd_ptr == wrt_ptr) begin
            empty <= 1'b1;
        end
        else begin
            empty <= 1'b0;
        end
    end

endmodule
