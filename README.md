# FPGA Cache Controller in VHDL

A direct-mapped, write-back cache controller for a Xilinx Spartan-3E (XC3S500E), verified on hardware with ChipScope Pro.

<p align="center">
  <img src="docs/images/system.png" alt="System block diagram">
</p>

## Highlights

- **256-byte cache:** 8 blocks of 32 bytes, with a 16-bit address
- **Write-back policy** with valid and dirty bits, so main memory is written only when a modified block is replaced
- **8-state FSM** that handles read and write hits, clean misses and dirty misses
- **Miss handling reuses the hit path:** after a block is loaded, the FSM goes straight to the read or write state without re-evaluating the request
- **Verified on the board:** measured latencies match the cycle-by-cycle analysis

## Performance

Cycles are counted from the CPU trigger until the controller is ready again. Times assume the board's 50 MHz clock (20 ns per cycle).

<div align="center">

| Parameter | Cycles | Time |
|---|:---:|:---:|
| Hit/miss determination | 4 | 80 ns |
| Data access | 2 | 40 ns |
| Block replacement | 64 | 1.28 µs |
| Read or write hit | 6 | 120 ns |
| Miss, clean block | 70 | 1.40 µs |
| Miss, dirty block | 134 | 2.68 µs |

</div>

A block transfer takes 64 cycles (32 bytes at 2 cycles each), so it dominates the miss cost.

### Faster miss handling

After loading a block, the FSM goes **straight to the read or write hit state**. It reuses the request it already has, so the CPU address is not evaluated again and hit determination is not repeated. This saves 4 cycles on every miss compared with running the request again from the start:

<div align="center">

| Miss type | Running the request again | This design |
|---|:---:|:---:|
| Clean block | 74 cycles | **70 cycles** |
| Dirty block | 138 cycles | **134 cycles** |

</div>

## How it works

The address is split into three fields:

| Bits | 15–8 | 7–5 | 4–0 |
|---|---|---|---|
| Field | Tag | Index | Offset |

<p align="center">
  <img src="docs/images/fsm.png" alt="Finite state machine">
</p>

<div align="center">

| State | Purpose | Next |
|---|---|---|
| S0 | Idle, ready for a request | S1 |
| S1 | Check tag, valid and dirty bits | S2–S7 |
| S2 | Write hit | S0 |
| S3 | Read hit | S0 |
| S4 / S5 | Write / read miss, clean: load block from main memory | S2 / S3 |
| S6 / S7 | Write / read miss, dirty: write old block back | S4 / S5 |

</div>

## Hardware captures by state

ChipScope captures from the board. Except for the idle capture, a coloured band under each waveform marks the states.

### S0: Idle

The controller waits with `CPU_RDY` high.

<p align="center">
  <img src="docs/images/state_s0.png" alt="S0: Idle">
</p>

### S1: Evaluate

One cycle to check the tag, valid and dirty bits, shown here before a read hit.

<p align="center">
  <img src="docs/images/state_s1.png" alt="S1: Evaluate">
</p>

### S2: Write hit

Instruction 2 writes `BB` into the cached block.

<p align="center">
  <img src="docs/images/state_s2.png" alt="S2: Write hit">
</p>

### S3: Read hit

Instruction 3 returns `AA` from the cache.

<p align="center">
  <img src="docs/images/state_s3.png" alt="S3: Read hit">
</p>

### S4: Write miss, clean

Instruction 1, partway through loading the block from main memory.

<p align="center">
  <img src="docs/images/state_s4.png" alt="S4: Write miss, clean">
</p>

### S5: Read miss, clean

Instruction 5 starts loading the block at `0x3340`.

<p align="center">
  <img src="docs/images/state_s5.png" alt="S5: Read miss, clean">
</p>

### S6: Write miss, dirty

Instruction 7 starts writing the old block back to main memory.

<p align="center">
  <img src="docs/images/state_s6.png" alt="S6: Write miss, dirty">
</p>

### S7: Read miss, dirty

Instruction 8 starts writing the old block back to main memory.

<p align="center">
  <img src="docs/images/state_s7.png" alt="S7: Read miss, dirty">
</p>

## Test sequence

A hardware pattern generator (`CPU_gen.vhd`) issues eight requests:

<div align="center">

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

</div>

## Repository layout

```
hdl/
  CacheController.vhd    FSM, cache directory, hit/miss logic
  SRAM.vhd               Cache data memory
  SDRAM.vhd              Main memory model (on-chip block RAM)
  CPU_gen.vhd            Test request generator
  TopLevelEntity.vhd     Top level with ChipScope cores
  TopLevelEntity_tb.vhd  Testbench (see Testbench section)
  CacheController.ucf    Pin constraints
  CacheController.xise   ISE project
  ipcore_dir/            ChipScope core definitions
docs/
  report.pdf             Full project report
sim/                     Self-checking testbench (GHDL)
```

## Running it

1. Open `hdl/CacheController.xise` in Xilinx ISE.
2. Regenerate the three ChipScope cores (`sysIcon`, `sysIla`, `sysVio`) from `ipcore_dir/`.
3. Synthesize, implement and program a Spartan-3E Starter Kit.
4. In ChipScope, use the VIO console to assert reset, then toggle trigger once per request.

## Testbench

`sim/cache_tb.vhd` is a self-checking testbench for the 8 instruction test sequence. It checks the cycle counts, state paths, data returned on reads and blocks written back to memory. It runs in [GHDL](https://github.com/ghdl/ghdl), with no board or ISE needed:

```
sh sim/run.sh
```

It connects the design modules directly, without the ChipScope cores. The older `hdl/TopLevelEntity_tb.vhd` does not drive the design, because `TopLevelEntity.vhd` takes reset and trigger from ChipScope.

## Limitations and next steps

- **SDRAM size:** the SDRAM was supposed to hold 2^16 words, but I reduced it to 2^15 because of hardware memory limits.
- **Block transfer time:** transferring a 32-word block should theoretically take 32 clock cycles, but this design takes 2 cycles per word. One cycle reads and prepares the data from one memory, and the other writes it into the destination using `SRAM_WEN` or `SDRAM_MSTRB`. A potential improvement is to prepare the data on the rising edge and write it on the falling edge, which could halve the transfer time if the memory interfaces support it.
