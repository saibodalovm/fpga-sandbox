module pwm_driver
(
    input  logic            clk,
    input  logic [5:0][7:0] bright,
    output logic [5:0]      led
);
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