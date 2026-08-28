# PeakRDL-regblock-flat-vhdl

## Register Access Levels

### sw = rw; hw = r;
Control Register	<reg>_<field>_o	Updated by SW write over AXI.

### sw = r; hw = w;
Status Register	<reg>_<field>_i	Updated continuously/sampled from HW input.

### sw = rw; hw = rw;
Shared / Handshake	<reg>_<field>_o, <field>_i, <field>_we_i	SW write over AXI, HW override via we_i strobe.

### sw = r; hw = r;
Read-Only Wire	<reg>_<field>_o	Constant value or read-only wire.


## Usage

`peakrdl regblock-flat-vhdl example/simple.rdl  -o test/simple.vhd --md-out doc.md`