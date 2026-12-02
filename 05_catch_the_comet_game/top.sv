module top
(
    input  logic       clk,
    input  logic       btn1,
    input  logic       btn2,
    output logic [5:0] led
);
    localparam int CLK_FREQ    = 27_000_000;
    localparam int START_LIMIT = CLK_FREQ / 2;
    localparam int MIN_LIMIT   = CLK_FREQ / 25;

    typedef enum logic [1:0] {
        PLAY,
        WIN_FLASH,
        LOSE_FLASH
    } state_t;

    state_t state = PLAY;

    logic btn1_pressed;

    btn_debounce u_dbn (
        .clk         (clk),
        .btn         (btn1),
        .btn_pressed (btn1_pressed)
    );

    logic [24:0] cnt   = '0;
    logic [24:0] limit = START_LIMIT;
    logic        tick  = 1'b0;

    always_ff @(posedge clk)
    begin
        if (cnt >= limit)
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

    logic [24:0] flash_cnt = '0;

    logic [5:0][7:0] bright;
    initial begin
        bright[0] = 8'd0;
        bright[1] = 8'd1;
        bright[2] = 8'd4;
        bright[3] = 8'd16;
        bright[4] = 8'd64;
        bright[5] = 8'd255;
    end

    always_ff @(posedge clk)
    begin
        case (state)
            PLAY: begin
                if (tick)
                begin
                    bright[0] <= bright[5];
                    bright[1] <= bright[0];
                    bright[2] <= bright[1];
                    bright[3] <= bright[2];
                    bright[4] <= bright[3];
                    bright[5] <= bright[4];
                end

                if (btn1_pressed)
                begin
                    flash_cnt <= '0;
                    if (bright[5] == 8'd255)
                    begin
                        state <= WIN_FLASH;
                        if (limit > MIN_LIMIT)
                            limit <= limit - (limit >> 2); //subtract 1/4, the game was too hard with dividng by two:)
                    end
                    else
                    begin
                        state <= LOSE_FLASH;
                        limit <= START_LIMIT;
                    end
                end
            end

            WIN_FLASH: begin
                bright[0] <= 8'd255; bright[1] <= 8'd255; bright[2] <= 8'd255;
                bright[3] <= 8'd255; bright[4] <= 8'd255; bright[5] <= 8'd255;

                if (flash_cnt >= CLK_FREQ / 2)
                begin
                    bright[0] <= 8'd0;  bright[1] <= 8'd1;  bright[2] <= 8'd4;
                    bright[3] <= 8'd16; bright[4] <= 8'd64; bright[5] <= 8'd255;
                    state     <= PLAY;
                end
                else
                    flash_cnt <= flash_cnt + 1'b1;
            end

            LOSE_FLASH: begin
                bright[0] <= 8'd255; bright[1] <= 8'd0; bright[2] <= 8'd255;
                bright[3] <= 8'd0;   bright[4] <= 8'd255; bright[5] <= 8'd0;

                if (flash_cnt >= CLK_FREQ / 2)
                begin
                    bright[0] <= 8'd0;  bright[1] <= 8'd1;  bright[2] <= 8'd4;
                    bright[3] <= 8'd16; bright[4] <= 8'd64; bright[5] <= 8'd255;
                    state     <= PLAY;
                end
                else
                    flash_cnt <= flash_cnt + 1'b1;
            end
        endcase
    end

    pwm_driver u_pwm (
        .clk    (clk),
        .bright (bright),
        .led    (led)
    );

endmodule
