# PeakRDL Regblock Flat VHDL

A PeakRDL exporter that generates a compact, flat VHDL register block from a SystemRDL description. It is designed to pair well with the Open-Logic AXI4-Lite slave and similar memory-mapped register interfaces.

This project focuses on a minimal generated RTL interface:

- software-visible register access over an address + data bus
- hardware-driven status inputs
- SW/HW shared registers with hardware write strobes
- generated package constants and register offsets
- optional markdown documentation export

## Why this exists

When building register maps for FPGA and SoC peripherals, it is convenient to describe the memory map once in SystemRDL and generate a hardware-ready VHDL register block. This exporter keeps the generated register block intentionally simple and flat, which makes it easy to integrate into designs that already use a lightweight AXI4-Lite slave implementation.

## Features

- Generates a VHDL register block entity and architecture
- Generates a matching VHDL package with register offsets and reset constants
- Supports common register access patterns
- Handles control/status register combinations such as:
  - `sw = rw; hw = r`
  - `sw = r; hw = w`
  - `sw = rw; hw = rw`
  - `sw = r; hw = r`

## Field semantics supported

### `sw = rw; hw = r`
Control register

- generated port: `<reg>_<field>_o`
- updated by software write over the register interface

### `sw = r; hw = w`
Status register

- generated port: `<reg>_<field>_i`
- updated continuously or sampled from hardware input

### `sw = rw; hw = rw`
Shared register / handshake

- generated ports: `<reg>_<field>_o`, `<reg>_<field>_i`, `<reg>_<field>_we_i`
- software writes are accepted, while hardware override is gated by a write strobe

### `sw = r; hw = r`
Read-only wire

- generated port: `<reg>_<field>_o`
- treated as constant or read-only hardware-driven value

## Install

```bash
python -m pip install -e .
```

## Usage

```bash
peakrdl regblock-flat-vhdl example/simple.rdl -o test/simple.vhd --md-out doc.md
```

You can also generate a C header alongside the VHDL module:

```bash
peakrdl regblock-flat-vhdl example/simple.rdl \
  -o test/simple.vhd \
  --header-out test/simple.h \
  --md-out doc.md
```

## Example

The repository includes a minimal SystemRDL example in [example/simple.rdl](example/simple.rdl) and generated output in the [test](test) directory.

## Important notes

- This exporter does not insert clock-domain crossing logic. All hardware input signals are assumed to be synchronous to `clk`.
- The read path is synchronous. `rd_data` is valid after the next cycle relative to the address request, so the interface contract should be considered a 1-cycle latency design.
- This is a generator for register blocks, not a full bus wrapper. It is intended to be used alongside a host-side bus implementation or a slave wrapper such as Open-Logic AXI4-Lite.

## License

This project is licensed under the Apache License 2.0. See [LICENSE](LICENSE) for details.

## Project status

This is an early-stage open-source project aimed at simple, flat, synthesizable register blocks for FPGA and ASIC-style hardware designs. Contributions, bug reports, and feature ideas are welcome.
