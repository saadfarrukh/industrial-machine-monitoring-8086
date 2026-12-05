# industrial-machine-monitoring-8086
Industrial Machine Monitoring, Fault Detection &amp; Maintenance Alert System built in 8086 Assembly Language (EMU8086) for Computer Organization and Assembly Language (COAL).
# Industrial Machine Monitoring, Fault Detection & Maintenance Alert System

An 8086 Assembly Language (`.COM`) console application built and simulated in **EMU8086** for the **Computer Organization and Assembly Language (COAL)** course.

## Overview
Unplanned industrial downtime costs manufacturers billions annually, and over 55% of facility maintenance remains reactive. This system models a real-world industrial monitoring setup (such as a factory air compressor feeding production machinery) by tracking temperature and pressure readings across three separate machines, classifying operating states, logging fault history, triggering preventive maintenance alerts, and simulating emergency shutdowns.

Team MEmebers
* **Abdullah** – Reg No: `2580184`
* **Raja Saad Farrukh** – Reg No: `2580211`

## Key Features
1. **Multi-Machine Monitoring:** Tracks 3 independent industrial machines using indexed memory arrays.
2. **Input Validation:** Restricts numeric input up to 3 digits and enforces valid sensor ranges (`0–150` for temperature, `0–100` for pressure).
3. **Rule-Based Fault Classification:** Evaluates each sensor reading and determines overall machine status based on the highest severity level (`Normal`, `Warning`, or `Critical`).
4. **Emergency Shutdown Simulation:** Automatically halts a machine (`STOPPED` state) upon detecting a `Critical` fault and blocks further monitoring until manually reset.
5. **Maintenance Alerts:** Triggers a maintenance warning once a machine accumulates **3 or more faults**.
6. **Machine Performance Report:** Displays current temperature, pressure, status, total inspections, fault count, critical fault count, and running/stopped state for all 3 machines.
7. **Fault Frequency Analysis:** Compares fault histories across all machines and identifies the machine with the highest fault count.
8. **Machine Reset:** Allows operators to reset a `STOPPED` machine back to `RUNNING` state.

## Fault Classification Thresholds

| Parameter | Normal (`0`) | Warning (`1`) | Critical (`2`) |
| :--- | :--- | :--- | :--- |
| **Temperature** | `0 – 70` | `71 – 90` | `91 – 150` |
| **Pressure** | `0 – 50` | `51 – 70` | `71 – 100` |

* **Overall Status:** Takes the higher severity code between Temperature and Pressure (`Overall = max(TempStatus, PressStatus)`).
* **Critical Action:** Simulates an emergency shutdown and locks the machine in `STOPPED` state.

## COAL & 8086 Assembly Concepts Applied
* **Registers & Arithmetic:** `AX`, `BX`, `CX`, `DX`, `SI`, `DI` with `MUL`, `DIV`, and `INC` for multi-digit ASCII-to-integer conversion and display.
* **Memory & Indexed Addressing:** Word and byte arrays (`[tempValues+SI]`, `[statusValues+BX]`) for multi-machine state tracking.
* **Control Flow & Flags:** `CMP`, conditional jumps (`JE`, `JNE`, `JB`, `JA`, `JBE`, `JAE`), and Carry Flag (`CF`) error handling.
* **Modular Procedures:** Reusable routines (`readNumber`, `printNumber`, `printStatus`) using stack preservation (`PUSH`/`POP`).
* **DOS Interrupts:** `INT 21h` (`01h` character input, `02h` character output, `09h` string display, `4Ch` program termination).

## How to Run
1. Install and open **EMU8086 Microprocessor Emulator**.
2. Open the source assembly file (`main.asm`) inside EMU8086.
3. Click **Emulate** (or press `F5`) to compile the `.COM` executable (`org 100h`).
4. Click **Run** in the emulator window and interact via the console menu (`1–5`).
5.
