# PULSE_NoC — 2×2 Mesh Network-on-Chip

A SystemVerilog implementation of a 2×2 mesh Network-on-Chip (NoC), featuring deterministic XY routing, input FIFO buffering, round-robin arbitration, and a 5×5 crossbar switching fabric. The design is developed for RTL-to-GDSII implementation using the SKY130A technology platform.


<img width="1297" height="915" alt="image" src="https://github.com/user-attachments/assets/9f3cd77a-ac0f-4723-9e2b-03f361cc6cab" />

## Architecture

- **Topology:** 2×2 mesh (4 routers)
- **Router architecture:** 5-port (North, South, East, West, Local)
- **Flit width:** 64 bits
- **FIFO depth:** 4 (parameterized)
- **Routing:** Deterministic XY routing
- **Arbitration:** Round-robin
- **Switching:** 5×5 crossbar
- **Flow control:** Valid-ready handshaking with backpressure support

## RTL Modules

| Module | Function |
|---|---|
| `noc_mesh_2x2` | Mesh interconnection |
| `noc_router` | Router datapath and control |
| `sync_fifo` | Input buffering |
| `rr_arbiter` | Output-port arbitration |
| `crossbar_5x5` | Flit switching |
| `xy_route_compute` | Next-hop computation |

## Verification

SystemVerilog testbenches validate routing, packet forwarding, and flow-control behavior.

**Mesh verification: 7/7 tests passed**
- Horizontal and vertical transfers
- Bidirectional router communication
- Diagonal multi-hop routing
- Backpressure behavior

## Implementation Platform

- **RTL:** SystemVerilog
- **Simulation:** Icarus Verilog
- **Lint:** Verilator
- **Physical design:** LanEx / LibreLane 3.0.4
- **PDK:** SkyWater SKY130A
- **Standard-cell library:** `sky130_fd_sc_hd`

## Design Status

- RTL development: Complete for current architecture
- Functional mesh verification: Passed
- Synthesis and physical implementation: In progress
- Setup timing optimization: In progress

## Conclusion

PULSE_NoC demonstrates the design and functional verification of a 2×2 mesh Network-on-Chip using modular RTL architecture. The integration of XY routing, round-robin arbitration, FIFO buffering, and crossbar switching provides a structured communication framework. Functional verification has successfully demonstrated packet routing and backpressure handling. Ongoing physical-design optimization focuses on improving timing performance and achieving implementation sign-off using the SKY130A technology platform.
