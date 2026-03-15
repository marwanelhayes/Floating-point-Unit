interface flp_interface 
(
    input bit clk
);
    import shared_pkg::*;
    import flp_item_pkg::*;

    localparam CLK = (CLK_PERIOD/5.0);
    localparam TIMER = (CLK_PERIOD/7.0);
    localparam SOFTWARE = (CLK_PERIOD/3.5);
    localparam EXTERNAL = (CLK_PERIOD/1.75);


    logic rst;
    logic valid;
    logic [ (FINAL_PRECISION == SINGLE) ? 31 : 63 :0] InA, InB;
    round_mode_t round_mode;
    fpu_operation_t operation;
    logic busy;
    logic done;
    logic Overflow, Underflow, NaN, Inf, Zero,InvalidDiv;
    logic [ (FINAL_PRECISION == SINGLE) ? 31 : 63 :0] Result;
    event rst_low,rst_high;


    //For clocking block the input output signal direction is with respect to the testbench not the design
    clocking cb @(posedge clk);
        default input #0 ; 

        input #CLK rst;
        input #CLK valid;
        input #CLK InA;
        input #CLK InB;
        input #CLK round_mode;
        input #CLK operation;

        input busy;
        input done;
        input Overflow;
        input Underflow;
        input NaN;
        input Inf;
        input Zero;
        input InvalidDiv;
        input Result;

    endclocking:cb

    task initialize ();
        rst <= 0;
        valid <= 0;
        InA <= 0;
        InB <= 0;
        round_mode <= round_mode_t'(0);
        operation <= fpu_operation_t'(0);
        repeat(5)
        begin
            @(cb);
        end
    endtask:initialize

    task drv2intf (flp_item drv);
        @(cb);
        valid <= drv.valid;
        InA <= drv.InA;
        InB <= drv.InB;
        round_mode <= drv.round_mode;
        operation <= drv.operation;
        #CLK rst <= 1'b1; //drv.rst;
    endtask:drv2intf

    task rst_monitor();
        forever
        begin
            fork
                begin
                    @(negedge rst);
                    -> rst_low;
                end
                begin
                    @(posedge rst);
                    -> rst_high;
                end
            join
        end
    endtask:rst_monitor


    task intf2mon (flp_item mon);
        //@(rst_high.triggered()); // Wait for reset to be deasserted before monitoring the outputs
        @(cb);
        mon.rst       = cb.rst;
        mon.valid     = cb.valid;
        mon.InA       = cb.InA;
        mon.InB       = cb.InB;
        mon.round_mode = cb.round_mode;
        mon.operation  = cb.operation;
        mon.busy      = cb.busy;
        mon.done      = cb.done;
        mon.Overflow  = cb.Overflow;
        mon.Underflow = cb.Underflow;
        mon.NaN       = cb.NaN;
        mon.Inf       = cb.Inf;
        mon.Zero      = cb.Zero;
        mon.InvalidDiv = cb.InvalidDiv;
        mon.Result    = cb.Result;

        if (cb.valid) 
        begin
            // Race: wait for done OR reset assertion
            fork
                begin : wait_done
                    @(posedge cb.done);
                end
                begin : wait_reset
                    @(rst_low.triggered());   // rst goes low = reset asserted
                end
            join_any
            disable fork;
            if(!cb.rst)
            begin
                mon.rst       = cb.rst;
                mon.valid     = cb.valid;
                mon.InA       = cb.InA;
                mon.InB       = cb.InB;
                mon.round_mode = cb.round_mode;
                mon.operation  = cb.operation;
                mon.busy      = cb.busy;
                mon.done      = cb.done;
                mon.Overflow  = cb.Overflow;
                mon.Underflow = cb.Underflow;
                mon.NaN       = cb.NaN;
                mon.Inf       = cb.Inf;
                mon.Zero      = cb.Zero;
                mon.InvalidDiv = cb.InvalidDiv;
                mon.Result    = cb.Result;
            end
            else
            begin
                mon.busy      = cb.busy;
                mon.done      = cb.done;
                mon.Overflow  = cb.Overflow;
                mon.Underflow = cb.Underflow;
                mon.NaN       = cb.NaN;
                mon.Inf       = cb.Inf;
                mon.Zero      = cb.Zero;
                mon.InvalidDiv = cb.InvalidDiv;
                mon.Result    = cb.Result;
            end
        end
endtask : intf2mon

    modport DUT 
    (
        input clk,
        rst,
        valid,
        InA,
        InB,
        round_mode,
        operation,

        output busy,
        done,
        Overflow,
        Underflow,
        NaN,
        Inf,
        Zero,
        InvalidDiv,
        Result
    );

    modport TEST (clocking cb); 
endinterface: flp_interface
