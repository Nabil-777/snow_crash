# Snow Crash — Linux Exploitation, Reverse Engineering & Privilege Escalation (16/16)

[![42 Network](https://img.shields.io/badge/42%20Network-1337%20Coding%20School-00BABC)](https://1337.ma/)
[![Completion](https://img.shields.io/badge/Levels%20Verified-16%2F16%20(11%20Mandatory%20%2B%205%20Bonus)-2EA043)](#vulnerability--exploitation-matrix)
[![Focus](https://img.shields.io/badge/Focus-Linux%20PrivEsc%20%7C%20RE%20%7C%20Kernel%20Ring--0-D73A49)](#attack-surface-coverage)
[![License: MIT](https://img.shields.io/badge/License-MIT-00BABC.svg)](LICENSE)

Complete, reproducible offensive security research and privilege-escalation documentation for **42 Network's Snow Crash (v4.0)** deliberately vulnerable Linux VM — covering **11/11 mandatory levels** and **5/5 bonus levels**, from ELF static analysis and build-tool command injection to WebAssembly/Python sandbox escapes, IPC state-machine flaws, Linux capabilities abuse, and **ring-0 kernel module credential override (`CAP_SYS_MODULE`)**.

> **Educational & Authorized Lab Disclaimer:** All exploits, scripts, C kernel modules, and writeups in this repository were developed strictly inside the isolated, authorized 42 Network `SnowCrash` training virtual machine for educational security research. Zero binaries are stored in this repository.

---

## Attack-Surface Coverage

```mermaid
mindmap
  root((Snow Crash 16/16))
    Binary & Static Analysis
      ELF .flag_data & .rodata Inspection
      Disk Image ELF Carving & Disassembly
      WASM / WAT Decompilation
    Injection & Sandbox Escapes
      CMake include() Injection
      GNU M4 esyscmd() Injection
      Perl use re 'eval' Regex RCE
      Python MRO Jail Escape
      WASI wasmtime --dir=/ Escape
      QuickJS std.popen() Chain
    IPC & Linux Internals
      /proc/pid/cmdline Leak
      UNIX Socket State-Machine Bypass
      /dev/shm Magic Trigger Protocol
      inotify Spool Exfiltration
      YAML Config shell=True Timer RCE
    Capabilities & Kernel Ring-0
      cap_dac_read_search File Read
      CAP_SYS_MODULE Custom .ko Cred Override
```

---

## Vulnerability & Exploitation Matrix

### Mandatory Levels (11/11 Verified)

| Level | Target / Service | Vulnerability Class | Exploitation Vector | Writeup |
| :--- | :--- | :--- | :--- | :--- |
| **level00** | SUID `hiro` | Cleartext Secret in Binary | Static inspection of custom ELF section `.flag_data` | [resources](level00/resources/README.md) |
| **level01** | `gargoyle.service` | Process Argument Exposure | Reading leaked credentials from `/proc/<pid>/cmdline` | [resources](level01/resources/README.md) |
| **level02** | `kourier` | Hardcoded Credential | Extracting cleartext secret from ELF `.rodata` | [resources](level02/resources/README.md) |
| **level03** | `burbclave` build pipeline | Build-System Code Injection | CMake `include()` injection via group-writable staging directory | [resources](level03/resources/README.md) |
| **level04** | `babel` macro processor | Macro Command Injection | GNU M4 `esyscmd()` arbitrary command execution via group-writable template | [resources](level04/resources/README.md) |
| **level05** | `metaverse.wasm` | WebAssembly / WASI Escape | Replacing group-writable `.wasm` module executed with `wasmtime --dir=/` | [resources](level05/resources/README.md) |
| **level06** | SUID `raven` + `raven.pl` | Regex Evaluation RCE | Group-writable `/etc/raven/raven.conf` combined with Perl `use re 'eval'` | [resources](level06/resources/README.md) |
| **level07** | SUID `snowcrash` (`jail.py`) | Python Sandbox Escape | Restricted shell breakout via Python MRO / object subclass traversal | [resources](level07/resources/README.md) |
| **level08** | `blacksun` UNIX socket daemon | Logic / State-Machine Flaw | Protocol state-machine bypass via `CHECK_STATE` flaw (`client.py`) | [resources](level08/resources/README.md) |
| **level09** | SUID `da5id` | Static Auth Token Leak | Recovering static authentication token (`Iheartpwnage`) from `.rodata` | [resources](level09/resources/README.md) |
| **level10** | Boss: SUID `enzo_runner` | Multi-Stage Chained Exploit | WASM payload replacement chained with QuickJS `std.popen()` injection | [resources](level10/resources/README.md) |

### Bonus Levels (5/5 Verified)

| Level | Target / Service | Vulnerability Class | Exploitation Vector | Writeup |
| :--- | :--- | :--- | :--- | :--- |
| **bonus01** | `ng` shared-memory daemon | Reverse Engineering & IPC Abuse | Writing magic trigger `0x13370042` to world-writable `/dev/shm/ng_channel` (`tune.py`) | [resources](bonus01/resources/README.md) |
| **bonus02** | `mafia` helper binary | Linux Capabilities Abuse | Leveraging `cap_dac_read_search=ep` to bypass DAC read permissions | [resources](bonus02/resources/README.md) |
| **bonus03** | `cic` inotify daemon | File-Spool Trigger Exfiltration | Crafting `delivery.json` (`"action":"report"`) in group-writable `/var/spool/cic` | [resources](bonus03/resources/README.md) |
| **bonus04** | `juanita.py` systemd timer | Config Injection (`shell=True`) | Injecting `services.executor.command` into group-writable `/etc/juanita/config.yaml` | [resources](bonus04/resources/README.md) |
| **bonus05** | `rife` kernel loader | Ring-0 Kernel Privilege Escalation | Abusing `cap_sys_module=ep` to load custom LKM (`rifec.c`), override creds to root & expose flag via `/proc` | [resources](bonus05/resources/README.md) |

---

## Repository Layout

Each level directory follows strict 42 evaluation discipline (zero compiled binaries):

```text
levelNN/ (or bonusNN/)
├── flag                      # Verified recovered flag
└── resources/
    ├── README.md             # Root-cause analysis, exploit chain & mitigation notes
    ├── session.txt           # Reproducible live terminal verification log
    └── <exploit artifacts>   # Source-only PoCs (.c, .py, .wat, .cmake, .m4, .sh, Makefile)
```

Additional documentation:
- [STATUS.md](STATUS.md) — Compact verification ledger across all 16 levels
- [docs/checklist.md](docs/checklist.md) — Evaluation readiness & non-binary hygiene checklist

---

## License

MIT © [Nabil Baghoughi](https://github.com/Nabil-777)
