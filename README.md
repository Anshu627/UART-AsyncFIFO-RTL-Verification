# UART Transceiver with Asynchronous FIFO

## Overview

This project implements a UART transmitter and receiver with asynchronous
FIFO buffering using Verilog RTL.

A SystemVerilog object-oriented testbench is developed without UVM to verify
UART data transmission, reception, FIFO operation, and loopback behavior.

---

## Features

### UART

- UART transmitter
- UART receiver
- 8-bit data
- One start bit
- One stop bit
- Parameterized clocks per bit
- UART TX/RX loopback verification

### Asynchronous FIFO

- Parameterized data width
- Parameterized FIFO depth
- Independent read and write clock domains
- Binary read/write pointers
- Gray-code pointer conversion
- Two-stage synchronizers
- Full detection
- Empty detection

### Verification

- SystemVerilog testbench
- Object-oriented transaction class
- Generator
- Driver
- Monitor
- Scoreboard
- Mailbox-based communication
- Constrained-random transaction generation
- Self-checking comparison
- SystemVerilog assertions

---

## Architecture

```text
                    SystemVerilog Testbench

                         Generator
                        /         \
                       /           \
                  gen2drv         gen2sb
                     |               |
                     v               |
                   Driver            |
                     |               |
                     v               v
              +----------------+  Scoreboard
              |    UART TOP    |      ^
              |                |      |
              | TX FIFO        |      |
              |    |           |      |
              | UART TX         |      |
              |    |           |      |
              |    TX ---------+------+
              |                |
              |    RX          |
              |    |           |
              | UART RX         |
              |    |           |
              | RX FIFO         |
              +----------------+
                     |
                   Monitor
                     |
                   mon2sb
                     |
                     v
                 Scoreboard

```

RTL Structure

rtl/
├── async_fifo.v
├── uart_tx.v
├── uart_rx.v
└── uart_top.v

async_fifo.v

Implements the asynchronous FIFO using Gray-coded read and write pointers.
The pointers are synchronized between clock domains using two flip-flop
synchronizers.

uart_tx.v

Implements UART serial transmission using a finite-state machine consisting
of:

IDLE
START
DATA
STOP
uart_rx.v

Implements UART reception by detecting the start bit and sampling the
incoming data bits.

uart_top.v

Integrates:

TX FIFO
UART transmitter
UART receiver
RX FIFO
Verification Structure
tb/
├── uart_transaction.sv
├── uart_generator.sv
├── uart_driver.sv
├── uart_monitor.sv
├── uart_scoreboard.sv
├── uart_tb_if.sv
└── uart_tb.sv

Transaction

Represents an 8-bit UART data transfer.

Generator

Creates constrained-random UART transactions.

Driver

Writes generated data into the TX FIFO interface.

Monitor

Reads received data from the RX FIFO interface.

Scoreboard

Compares expected generated data against received data.

Mailboxes

Mailboxes are used for communication between:

Generator and Driver
Generator and Scoreboard
Monitor and Scoreboard
Verification Flow
Random Transaction
        |
        v
    Generator
        |
        +----------------+
        |                |
        v                v
     Driver         Scoreboard
        |
        v
     TX FIFO
        |
        v
     UART TX
        |
        v
      Loopback
        |
        v
     UART RX
        |
        v
     RX FIFO
        |
        v
     Monitor
        |
        v
    Scoreboard
        |
        v
   PASS / FAIL

Assertions

Basic SystemVerilog assertions are included to verify that:

TX FIFO is not written while full.
RX FIFO is not read while empty.
Verification Plan
Test 1 — Basic transmission

Transmit individual UART bytes and verify reception.

Test 2 — Multiple bytes

Transmit a sequence of multiple bytes through the TX FIFO.

Test 3 — Random data

Generate constrained-random 8-bit data values and compare received data
against the expected sequence.

Test 4 — FIFO full condition

Exercise the TX FIFO until the full condition is reached.

Test 5 — FIFO empty condition

Read received data until the RX FIFO becomes empty.

Test 6 — UART loopback

Connect UART TX directly to UART RX and verify end-to-end transmission.

Tools
Verilog
SystemVerilog
Icarus Verilog
Verilator
GTKWave
Project Status

RTL modules and the SystemVerilog verification environment are organized
as separate reusable components.

The RTL has been structured for linting and simulation using standard
Verilog/SystemVerilog simulators.

The UVM methodology is intentionally not used in this project; instead,
a lightweight SystemVerilog OOP-based testbench with mailboxes is used.


