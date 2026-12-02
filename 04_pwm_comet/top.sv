module top
(
    input  logic       clk,
    input  logic       btn1,
    input  logic       btn2,
    output logic [5:0] led
);
    logic [24:0] cnt  = '0;
    logic        tick = 1'b0;

    always_ff @(posedge clk)
    begin
        if (cnt >= 25'd2_700_000)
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

    logic [7:0] bright [0:5];
    initial begin
        bright[0] = 8'd255;
        bright[1] = 8'd64;
        bright[2] = 8'd16;
        bright[3] = 8'd4;
        bright[4] = 8'd1;
        bright[5] = 8'd0; 
    end

    always_ff @(posedge clk)
    begin
        if (tick)
        begin
            bright[0] <= bright[5];
            bright[1] <= bright[0];
            bright[2] <= bright[1];
            bright[3] <= bright[2];
            bright[4] <= bright[3];
            bright[5] <= bright[4];
        end
    end

    logic [7:0] pwm_cnt = '0;
    always_ff @(posedge clk)
        pwm_cnt <= pwm_cnt + 1'b1;

    logic [5:0] light;
    assign light[0] = (pwm_cnt < bright[0]);
    assign light[1] = (pwm_cnt < bright[1]);
    assign light[2] = (pwm_cnt < bright[2]);
    assign light[3] = (pwm_cnt < bright[3]);
    assign light[4] = (pwm_cnt < bright[4]);
    assign light[5] = (pwm_cnt < bright[5]);

    assign led = ~light;

endmodule