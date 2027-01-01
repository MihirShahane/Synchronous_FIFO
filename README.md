# Synchronous FIFO Buffer

A 16-bit synchronous FIFO implemented in Verilog. The design is split into four modules: the top-level module, memory, write control, and read control.

## Overview

The FIFO can store up to 16 words, with each word being 16 bits wide. It uses separate read and write pointers to keep track of the next memory location to access.

Both pointers are 5 bits wide. The lower 4 bits select one of the 16 memory locations, while the most significant bit is used to detect pointer wrap-around.

| Parameter | Value |
|---|---|
| FIFO type | Synchronous |
| Data width | 16 bits |
| Depth | 16 words |
| Total storage | 256 bits |
| Pointer width | 5 bits |
| Address width | 4 bits |
| Clock | Single clock (`clk`) |
| Reset | Active-high |

## Project Structure

```text
.
├── top.v
├── memory.v
├── write.v
├── read.v
└── README.md
```

The storage module in the supplied files is named `memory(2).v`. It can be renamed to `memory.v` to match the structure above.

## Modules

### 1. Top Module (`top.v`)

The top module connects the memory, read-control, and write-control modules.

**Inputs**

| Signal | Width | Description |
|---|---:|---|
| `clk` | 1 bit | Clock input |
| `rst` | 1 bit | Active-high reset |
| `rd_enable` | 1 bit | Read request |
| `wrt_enable` | 1 bit | Write request |
| `wrt_data` | 16 bits | Data to be written into the FIFO |

**Outputs**

| Signal | Width | Description |
|---|---:|---|
| `full` | 1 bit | Indicates that the FIFO is full |
| `empty` | 1 bit | Indicates that the FIFO is empty |
| `rd_data` | 16 bits | Data read from the FIFO |

The top module generates two qualified enable signals:

- `wrt_enable_fifo = wrt_enable & ~full`
- `rd_enable_fifo = rd_enable & ~empty`

This prevents a write request from reaching the memory when the FIFO is full and prevents a read request when the FIFO is empty.

### 2. Memory Module (`memory(2).v`)

The memory module stores the data written into the FIFO.

```verilog
reg [15:0] fifo [0:15];
```

This declares 16 memory locations, each 16 bits wide.

**Inputs:** `clk`, `rst`, `wrt_enable`, `rd_enable`, `wrt_ptr`, `rd_ptr`, and `wrt_data`.

**Output:** `rd_data`.

The module performs the following operations:

- When `wrt_enable` is high, data is written to the location selected by the lower 4 bits of `wrt_ptr`.
- When `rd_enable` is high, data from the location selected by the lower 4 bits of `rd_ptr` is assigned to `rd_data`.
- The read output is cleared when reset is asserted.

Both read and write operations are synchronous and take place on the rising edge of the clock. The memory contents themselves are not cleared by reset.

### 3. Write Control Module (`write.v`)

This module handles the write pointer and generates the `full` flag.

**Inputs:** `clk`, `rst`, `wrt_enable`, and `rd_ptr`.

**Outputs:** `wrt_ptr` and `full`.

The write pointer is 5 bits wide and is reset to zero. It increments when a write is enabled and the FIFO is not full.

The full condition is detected using the following comparison:

```verilog
{~wrt_ptr[4], wrt_ptr[3:0]} == rd_ptr
```

The most significant bit is inverted before comparing the pointers. This allows the logic to distinguish between the FIFO being full and empty when their lower address bits are equal.

### 4. Read Control Module (`read.v`)

This module handles the read pointer and generates the `empty` flag.

**Inputs:** `clk`, `rst`, `rd_enable`, and `wrt_ptr`.

**Outputs:** `rd_ptr` and `empty`.

The read pointer is reset to zero and increments when a read is enabled and the FIFO is not empty.

The empty condition is detected by comparing the read and write pointers:

```verilog
rd_ptr == wrt_ptr
```

When both pointers are equal, the FIFO is empty.

## How the FIFO Works

1. The input data is presented on `wrt_data`, and the write request is asserted.
2. If the FIFO is not full, the data is written to the memory location pointed to by `wrt_ptr`.
3. The write pointer advances after an accepted write.
4. When a read request is received, the FIFO checks the `empty` flag.
5. If the FIFO is not empty, the data at the current read-pointer location is placed on `rd_data`.
6. The read pointer advances after an accepted read.
7. The `full` and `empty` flags indicate whether the FIFO can accept another write or provide another read.

## Verification

The following cases are useful when testing the FIFO:

- Reset the FIFO and check the initial pointer and flag values.
- Try reading from an empty FIFO.
- Write a single word and read it back.
- Write multiple words and check that they are read in the correct order.
- Fill all 16 locations and check the `full` flag.
- Try writing when the FIFO is full.
- Read from a full FIFO and check whether another write can be accepted.
- Empty the FIFO and check the `empty` flag.
- Test pointer wrap-around by performing more than 16 reads and writes.
- Assert read and write requests on the same clock edge.
- Apply reset while the FIFO contains data.

## Current Status

The project contains the basic structure of a 16-entry, 16-bit synchronous FIFO, with separate modules for storage and pointer control. The next step is to resolve the RTL issues listed above and verify the design using a testbench.
