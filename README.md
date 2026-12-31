# UART Receiver on Basys 3 FPGA

A UART receiver implemented in Verilog HDL for the **Digilent Basys 3 FPGA board**. The project receives ASCII data from a computer through the USB-UART interface, displays the received byte on LEDs, and shows its decimal ASCII value on the four-digit seven-segment display. It also includes a Verilog testbench for simulating UART reception.

## Features

- UART reception at 9600 baud, 8-N-1 format.
- Two-stage synchronization of the asynchronous UART input.
- FSM-based UART receiver with start-bit detection and stop-bit checking.
- Received byte displayed on LEDs.
- Six-bit counter for successfully received bytes.
- Error indication for an invalid stop bit.
- Four-digit multiplexed seven-segment display.
- Python-based serial communication using `pyserial`.
- Verilog testbench for simulation and basic verification.

## Hardware and Software Requirements

- Digilent Basys 3 FPGA board
- Xilinx Vivado Design Suite
- USB cable for FPGA programming and UART communication
- Python 3 and `pyserial`
- Icarus Verilog for simulation
- GTKWave (optional, for waveform viewing)

## Project Structure

| File | Description |
|---|---|
| `uart_rx_ctrl.v` | UART receiver controller and FSM |
| `uart_rx_top_seven_segment.v` | Top-level module integrating the receiver, LEDs and display |
| `seven_segment_ascii.v` | Decimal conversion and seven-segment display multiplexing |
| `Basys-3-Master.xdc` | FPGA pin constraints |
| `uart_receiver.py` | Python script for sending ASCII data over UART |
| `tb_uart_rx_top.v` | Testbench for simulating UART reception |

## Working Principle

1. The computer transmits ASCII data through the Basys 3 USB-UART interface.
2. The FPGA receives the serial signal through the `RsRx` input.
3. The receiver synchronizes the incoming signal and detects the UART start bit.
4. The FSM samples the eight data bits and checks the stop bit.
5. When a valid byte is received, the receiver produces a `data_ready` pulse.
6. The top-level module updates the stored byte and LED outputs.
7. The seven-segment module converts the received byte into its unsigned decimal value and displays it.

## LED Indications

| LEDs | Function |
|---|---|
| `led[7:0]` | Most recently received valid byte in binary |
| `led[8]` | Stop-bit error indicator |
| `led[14:9]` | Six-bit counter of valid bytes received |
| `led[15]` | Unused |

The valid-byte counter wraps around after reaching 63.

## Seven-Segment Display

The display shows the **decimal ASCII value** of the most recently received byte.

| Character sent | ASCII decimal value displayed |
|---|---:|
| `A` | 65 |
| `B` | 66 |
| `5` | 53 |
| `i` | 105 |

When multiple characters are transmitted, the display updates for each received byte and ultimately shows the value of the last byte received.

## Simulation Using the Testbench

The file `tb_uart_rx_top.v` simulates the UART receiver by generating a 9600-baud serial signal. It sends test data to the receiver and checks the received byte using the LED output.

The testbench sends ASCII `A`, whose hexadecimal value is `8'h41` and decimal value is `65`. It also includes a preceding test frame with different data bits.

### Run using Icarus Verilog

Open a terminal in the project directory and execute:

```bash
iverilog -g2012 -s tb_uart_rx_top -o test.vvp tb_uart_rx_top.v uart_rx_ctrl.v uart_rx_top_seven_segment.v seven_segment_ascii.v
vvp test.vvp
```

The testbench displays the received byte and reports whether the comparison against `8'h41` passes.

**Note:** The testbench currently contains two test frames. The first frame does not transmit ASCII `A`; only the second frame is intended to send `8'h41`. The simulation result depends on the receiver's reset polarity, sampling logic and timing.

### View waveforms (optional)

To generate a VCD waveform, add the following inside the testbench's `initial` block:

```verilog
$dumpfile("uart_rx.vcd");
$dumpvars(0, tb_uart_rx_top);
```

Then run:

```bash
vvp test.vvp
gtkwave uart_rx.vcd
```

Waveforms can help inspect the serial input, clock, reset and received LED data.

## Implementation in Vivado

1. Create a Vivado project targeting the Basys 3 FPGA board.
2. Add the Verilog source files:
   - `uart_rx_ctrl.v`
   - `uart_rx_top_seven_segment.v`
   - `seven_segment_ascii.v`
3. Add `Basys-3-Master.xdc` as the constraints file.
4. Set `UART_rx_top` as the top module.
5. Run synthesis and implementation.
6. Generate the bitstream.
7. Program the Basys 3 board.

The testbench is for simulation and should not be selected as the FPGA synthesis top module.

## Python UART Sender

Install the required package:

```bash
python -m pip install pyserial
```

Check the COM port assigned to the Basys 3 board and update the `PORT` variable in `uart_receiver.py` if necessary.

```python
PORT = "COM6"
BAUD = 9600
```

Run the script:

```bash
python uart_receiver.py
```

Enter a character or word and press Enter to transmit it. Type `exit` to close the program.

The Python script transmits ASCII data but does not receive responses from the FPGA.

## Reset and Error Handling

- Press the centre button (`btnC`) to reset the receiver.
- A valid received byte updates the display, LEDs and byte counter.
- A detected stop-bit error sets the error LED.
- The error LED remains set until reset.

## Limitations

- Only 8-N-1 UART reception is supported.
- UART parity checking is not implemented.
- The display shows decimal ASCII values rather than character glyphs.
- The Python script supports transmission only.
- The byte counter is six bits wide and wraps around after 63.
- The testbench performs basic simulation checks; it is not an exhaustive verification environment.

## Future Improvements

- Implement a receive FIFO for buffering multiple bytes.
- Add hexadecimal display mode.
- Implement configurable parity support.
- Improve error reporting and status indications.
- Expand the testbench to verify multiple characters, invalid stop bits and reset behavior.

## Author

- **Soumyadip Mallick**
- Bachelor of Technology, 2029
- Electronics and Communication Engineering
- Indian Institute of Technology Bhubaneswar
