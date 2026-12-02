module top
(
    input  logic       clk,
    input  logic       btn1,
    input  logic       btn2,
    output logic [5:0] led
);
    wire rst_pressed = ~btn1 && ~btn2;
    wire [24:0] limit = btn1 ? 25'd13_500_000 : 25'd2_700_000;

    logic [24:0] cnt   = '0;
    logic        tick  = '0;
    logic [5:0]  light = 6'b000001;

    always_ff @ (posedge clk)
    begin
        if (rst_pressed)
        begin
            cnt  <= '0;
            tick <= 1'b0;
        end
        else if (cnt >= limit)
        begin
            cnt  <= '0;
            tick <= 1'b1;
        end
        else
        begin
            cnt  <= cnt + 1'b1;
            tick <= 1'b0;
        end
    end

    always_ff @ (posedge clk)
    begin
        if (rst_pressed)
            light <= 6'b000001;
        else if (tick)
        begin
            if (~btn2)
                light <= {light[0], light[5:1]};
            else
                light <= {light[4:0], light[5]};
        end
    end

    assign led = ~light;

endmodule
