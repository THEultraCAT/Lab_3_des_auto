module intersection_de1 (
    input  wire       CLOCK_50,
    input  wire       KEY0,
    input  wire [7:0] SW,
    output wire [3:0] LEDR,
    output wire [3:0] LEDG
);
    reg [7:0] sw_meta;
    reg [7:0] sw_sync;
    wire [7:0] lights;

    always @(posedge CLOCK_50 or negedge KEY0) begin
        if (!KEY0) begin
            sw_meta <= 8'b0;
            sw_sync <= 8'b0;
        end else begin
            sw_meta <= SW;
            sw_sync <= sw_meta;
        end
    end

    nios_system system_on_chip (
        .clk_clk(CLOCK_50),
        .reset_reset_n(KEY0),
        .switches_export(sw_sync),
        .leds_export(lights)
    );

    // DE1 has no yellow LEDs. LEDR[1] and LEDR[3] mark the yellow phases.
    assign LEDR = {lights[4:3], lights[1:0]};
    assign LEDG = {lights[7:6], lights[5], lights[2]};
endmodule
