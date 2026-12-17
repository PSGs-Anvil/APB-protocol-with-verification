# APB Protocol with Verification

A 32-bit Verilog APB master performs a write and a read at address `0xABCD1234`. The testbench acts as the peripheral and delays both transfers so you can see how the master handles wait states.

- [APB_master.v](APB_master.v) implements the three-state controller and read data register.
- [tb.v](tb.v) generates a 100 MHz clock, applies reset and drives the requests and peripheral responses.

## Reading the Vivado waveform

![Vivado simulation showing a write followed by a read with two ready pulses](WAVEFORM.png)

Start at the yellow cursor at **50 ns**. Both `pselx` and `penable` are high, but `pready` is low. The master holds the address and write data steady. The transfer completes on the next rising clock edge that samples all three signals high.

| Event in the capture | Write | Read |
| --- | --- | --- |
| SETUP begins | 25 ns | 85 ns |
| ACCESS begins | 35 ns | 95 ns |
| Rising edges that sample a wait | 45 and 55 ns | 105 and 115 ns |
| Peripheral raises PREADY | 60 ns | 120 ns |
| Transfer completes | 65 ns | 125 ns |

At **125 ns**, `rdata` changes to `0x12345678`. The testbench supplies that value directly on `prdata`. This demonstrates read capture. There is no slave memory or automatic pass/fail check. To see the distinction, change only `prdata` in the testbench and watch which value appears on `rdata`.

## How the master works

<img src="FSM.jpg" alt="Hand-drawn APB state machine with IDLE, SETUP and ACCESS transitions" width="480">

| State | PSELx | PENABLE | What the master does |
| --- | --- | --- | --- |
| IDLE | 0 | 0 | Waits for a request on `transfer`. |
| SETUP | 1 | 0 | Registers the address, direction and write data for one cycle. |
| ACCESS | 1 | 1 | Holds the request until a rising clock edge samples `pready` high. |

On completion, a new request takes the controller directly to SETUP. Otherwise it returns to IDLE. The supplied testbench leaves a gap between requests.

## Timing references

The diagrams compare immediate and delayed responses. The testbench exercises the delayed cases. Count wait states at rising edges during ACCESS, not by counting the falling edges in the stimulus.

### Write transfers

With `pwrite = 1`, the master holds `pwdata` and `paddr` stable until the transfer completes.

| No wait states | With wait states |
| --- | --- |
| ![Write completing at T3](WRITE.png) | ![Write extended until T5](WRITE_WAIT.png) |

### Read transfers

With `pwrite = 0`, the master samples `prdata` on the completing edge. The shaded region shows when the peripheral need not provide valid read data yet.

| No wait states | With wait states |
| --- | --- |
| ![Read completing at T3](READ.png) | ![Read extended until T5](READ_WAIT.png) |

## Run in Vivado

1. Add `APB_master.v` under **Design Sources** and `tb.v` under **Simulation Sources**.
2. Set `tb` as the simulation top and select **Run Behavioral Simulation**.
3. Run until `$finish`. Use **Zoom Fit** and set the address and data buses to hexadecimal.
4. Compare `pselx`, `penable`, `pready` and `rdata` with the waveform above.

The capture shows the first request at 20 ns. Reset release at `#20` coincides with a falling clock edge, so a simulator can start the request one cycle later. The relative timing stays the same.

[APB tutorial used for this exercise](https://www.youtube.com/watch?v=WFYG1ST5pko)
