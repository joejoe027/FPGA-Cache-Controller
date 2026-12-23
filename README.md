# FPGA Cache Controller in VHDL

A direct-mapped, write-back cache controller for a Xilinx Spartan-3E (XC3S500E), verified on hardware with ChipScope Pro. Built as Project 1 of COE758 Digital Systems Engineering at Toronto Metropolitan University.

![System block diagram](docs/images/system.png)

## Highlights

- **256-byte cache:** 8 blocks of 32 bytes, with a 16-bit address
- **Write-back policy** with valid and dirty bits, so main memory is written only when a modified block is replaced
- **8-state FSM** that handles read and write hits, clean misses and dirty misses
- **Miss handling reuses the hit path:** after a block is loaded, the FSM goes straight to the read or write state without re-evaluating the request
- **Verified on the board:** measured latencies match the cycle-by-cycle analysis

## Performance

Cycles are counted from the CPU trigger until the controller is ready again. Times assume the board's 50 MHz clock (20 ns per cycle).

| Transaction | Cycles | Time |
|---|---:|---:|
| Read or write hit | 6 | 120 ns |
| Miss, clean block | 70 | 1.40 µs |
| Miss, dirty block | 134 | 2.68 µs |

A block transfer takes 64 cycles (32 bytes at 2 cycles each), so it dominates the miss cost.

## How it works

The address is split into three fields:

| Bits | 15–8 | 7–5 | 4–0 |
|---|---|---|---|
| Field | Tag | Index | Offset |

![Finite state machine](docs/images/fsm.png)

| State | Purpose | Next |
|---|---|---|
| S0 | Idle, ready for a request | S1 |
| S1 | Check tag, valid and dirty bits | S2–S7 |
| S2 | Write hit | S0 |
| S3 | Read hit | S0 |
| S4 / S5 | Write / read miss, clean: load block from main memory | S2 / S3 |
| S6 / S7 | Write / read miss, dirty: write old block back | S4 / S5 |

## Hardware captures by state

ChipScope captures from the board. Except for the idle capture, a coloured band under each waveform marks the states.

### S0: Idle

The controller waits with `CPU_RDY` high.

![S0: Idle](docs/images/state_s0.png)

### S1: Evaluate

One cycle to check the tag, valid and dirty bits, shown here before a read hit.

![S1: Evaluate](docs/images/state_s1.png)

### S2: Write hit

Instruction 2 writes `BB` into the cached block.

![S2: Write hit](docs/images/state_s2.png)

### S3: Read hit

Instruction 3 returns `AA` from the cache.

![S3: Read hit](docs/images/state_s3.png)

### S4: Write miss, clean

Instruction 1, partway through loading the block from main memory.

![S4: Write miss, clean](docs/images/state_s4.png)

### S5: Read miss, clean

Instruction 5 starts loading the block at `0x3340`.

![S5: Read miss, clean](docs/images/state_s5.png)

### S6: Write miss, dirty

Instruction 7 starts writing the old block back to main memory.

![S6: Write miss, dirty](docs/images/state_s6.png)

### S7: Read miss, dirty

Instruction 8 starts writing the old block back to main memory.

![S7: Read miss, dirty](docs/images/state_s7.png)

## Test sequence

A hardware pattern generator (`CPU_gen.vhd`) issues eight requests:

| # | Operation | Address | Result |
|---|---|---|---|
| 1 | Write `AA` | `0x1100` | Miss, clean |
| 2 | Write `BB` | `0x1102` | Hit |
| 3 | Read | `0x1100` | Hit |
| 4 | Read | `0x1102` | Hit |
| 5 | Read | `0x3346` | Miss, clean |
| 6 | Read | `0x4444` | Miss, clean |
| 7 | Write `CC` | `0x5504` | Miss, dirty |
| 8 | Read | `0x6606` | Miss, dirty |

## Repository layout

```
hdl/
  CacheController.vhd    FSM, cache directory, hit/miss logic
  SRAM.vhd               Cache data memory
  SDRAM.vhd              Main memory model (on-chip block RAM)
  CPU_gen.vhd            Test request generator
  TopLevelEntity.vhd     Top level with ChipScope cores
  TopLevelEntity_tb.vhd  Testbench (see note below)
  CacheController.ucf    Pin constraints
  CacheController.xise   ISE project
  ipcore_dir/            ChipScope core definitions
docs/
  report.pdf             Full project report
```

## Running it

1. Open `hdl/CacheController.xise` in Xilinx ISE.
2. Regenerate the three ChipScope cores (`sysIcon`, `sysIla`, `sysVio`) from `ipcore_dir/`.
3. Synthesize, implement and program a Spartan-3E Starter Kit.
4. In ChipScope, use the VIO console to assert reset, then toggle trigger once per request.

**Simulation note:** `TopLevelEntity.vhd` takes reset and trigger from the ChipScope VIO core, not from its `rst` and `trig` ports. To use the testbench, connect those ports to `CPU_gen` and `CacheController` and bypass the ChipScope cores.

## Limitations and next steps

- "SDRAM" is modelled with on-chip block RAM, not the board's external memory. It holds 32 KB, so address bit 15 is ignored.
- Block transfers use 2 cycles per byte. Overlapping the next read with the current write would approach 1 cycle per byte.
- The constraints file has no clock period constraint.
