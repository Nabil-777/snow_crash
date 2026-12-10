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
| bonus01 | `ng` daemon reads a magic trigger (`0x13370042`) from world-writable `/dev/shm/ng_channel` and copies `flagbonus01`'s `.flag` into it | `fa6v5ateaw21peobuub8ipe6s` | **[OK]** |
| bonus02 | `mafia` helper (a `cat`) carries file capability `cap_dac_read_search=ep` → reads any file, incl. `/home/flagbonus02/.flag` | `cfiioecfib9aobid1abfa0ci8` | **[OK]** |
| bonus03 | `cic` inotify daemon (flagbonus03) on group-writable `/var/spool/cic`; a `delivery.json` with `"action":"report"` makes it copy `/home/flagbonus03/.flag` to world-readable `/tmp/cic_report` | `mof3b3iud5c3p35bsv9aua0bj` | **[OK]** |
| bonus04 | group-writable `/etc/juanita/config.yaml` → `juanita.py` runs `services.executor.command` with `subprocess.run(shell=True)` as flagbonus04 (60 s timer) | `oo0eoaiia5ei8oo9xasah2ihu` | **[OK]** |
| bonus05 | `rife` loader has `cap_sys_module=ep`; load a custom `.ko` (ring-0), override creds to root, read `/home/flagbonus05/.flag` via `/proc` | `7oa2eihe3ohohzee5gob2aing` | **[OK]** |

**Bonus part: 5/5 bonus levels completed, verified, and documented.**
