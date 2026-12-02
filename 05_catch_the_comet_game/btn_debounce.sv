module btn_debounce
(
    input  logic clk,
    input  logic btn,
    output logic btn_pressed
);
    logic [18:0] cnt     = '0;
    logic        db_tick = 1'b0;

    always_ff @(posedge clk)
    begin
        if (cnt >= 19'd270_000)
        begin
            cnt     <= '0;
            db_tick <= 1'b1;
        end
        else
        begin
            cnt     <= cnt + 1'b1;
            db_tick <= 1'b0;
        end
    end

    logic btn_prev = 1'b1;

    always_ff @(posedge clk)
    begin
        btn_pressed <= 1'b0;
        if (db_tick)
        begin
            btn_prev <= btn;
            if (btn_prev && ~btn)
                btn_pressed <= 1'b1;
        end
    end

endmodule
