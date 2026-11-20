# Status

Legend: **[OK]** confirmed from real terminal output on the live SnowCrash VM — **[ ]** not started.

## Mandatory

| Level | Vector | Flag | Status |
|-------|--------|------|--------|
| level00 | SUID `hiro` — credential in plaintext in ELF section `.flag_data` | `f2av5il02puano7naaf6adaf3a` | **[OK]** |
| level01 | `gargoyle.service` — credential leaked via `/proc/<pid>/cmdline` argv | `kooda7puivaav1idi4f57q8iq0` | **[OK]** |
| level02 | `kourier` — cleartext credential in `.rodata` | `qi0mauch9ahksha8b6dfe3p0kq` | **[OK]** |
| level03 | CMake `include()` injection via group-writable `burbclave` staging dir | `b209ea91ad7a5c2a0b0f4e195ca4` | **[OK]** |
| level04 | M4 `esyscmd()` injection via group-writable `babel` template | `ne2searoevaevoem4ov4ar8ap` | **[OK]** |
| level05 | WASI filesystem escape (`wasmtime --dir=/`) via group-writable `metaverse.wasm` | `viuaaale9huek52boumoomioc` | **[OK]** |
| level06 | SUID `raven` wrapper + group-writable `raven.conf` + Perl `use re 'eval'` | `wizelohxamaiuiia2uinaes4a` | **[OK]** |
| level07 | SUID `snowcrash` restricted shell (`jail.py`) — Python sandbox MRO escape | `fiumuikeil8rung8ahcuiperb` | **[OK]** |
| level08 | UNIX socket daemon `blacksun` — state machine bypass via `CHECK_STATE` flaw | `s5cAhoAfNT9GrgqykhZavyBg9` | **[OK]** |
| level09 | SUID `da5id` — static token inspection (`Iheartpwnage` in `.rodata`) | `s19q3m3u4toaequegh8ahpicel` | **[OK]** |
| level10 | Boss fight: SUID `enzo_runner` — WASM replacement + QuickJS `std.popen()` injection | `g457ws0du8osi4t4tlea00cxe` | **[OK]** |

**Mandatory part: 11/11 levels completed, fully verified, and documented with real terminal sessions.**

## Bonus

| Level | Vector | Flag | Status |
|-------|--------|------|--------|
| bonus01 | - | - | [ ] |
| bonus02 | - | - | [ ] |
| bonus03 | - | - | [ ] |
| bonus04 | - | - | [ ] |
| bonus05 | - | - | [ ] |
