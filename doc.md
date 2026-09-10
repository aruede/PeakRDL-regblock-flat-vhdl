# SIMPLE Register Map Documentation

## Register Summary

| Register | Offset | Description |
| :--- | :---: | :--- |
| [SCRATCH](#SCRATCH) | `x"00000000"` | Scratchpad register for testing, no hardware access. |
| [FIFO](#FIFO) | `x"00000004"` | - |
| [UUID](#UUID) | `x"0000000C"` | - |
| [INTERRUPTS](#INTERRUPTS) | `x"00000010"` | - |

---

## Detailed Register Descriptions


### SCRATCH

* **Offset:** `x"00000000"` (`0` bytes)
* **Description:** Scratchpad register for testing, no hardware access.

| Bits | Field | SW Access | HW Access | Reset | Description |
| :---: | :--- | :---: | :---: | :---: | :--- |
| 31:0 | **pad** | RW | NA | `0x1234BEEF` | - |


### FIFO

* **Offset:** `x"00000004"` (`4` bytes)

| Bits | Field | SW Access | HW Access | Reset | Description |
| :---: | :--- | :---: | :---: | :---: | :--- |
| 0 | **full** | R | W | `0x0` | - |
| 1 | **empty** | R | W | `0x0` | - |
| 31:16 | **prog_full** | RW | R | `0x0` | - |


### UUID

* **Offset:** `x"0000000C"` (`12` bytes)

| Bits | Field | SW Access | HW Access | Reset | Description |
| :---: | :--- | :---: | :---: | :---: | :--- |
| 15:0 | **uuid** | R | W | `0x0` | - |


### INTERRUPTS

* **Offset:** `x"00000010"` (`16` bytes)

| Bits | Field | SW Access | HW Access | Reset | Description |
| :---: | :--- | :---: | :---: | :---: | :--- |
| 0 | **test_ir** | RW (W1C) | RW | `0x0` | - |

