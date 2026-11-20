# Status

Legend: **[OK]** confirmed from real terminal output - **[?]** value claimed but
not proven on this VM - **[ ]** not started.

## Mandatory

| Level | Vector | Flag | Status |
|-------|--------|------|--------|
| level00 | SUID `hiro` - credential in plaintext in ELF section `.flag_data` | `f2av5il02puano7naaf6adaf3a` | **[OK]** verified via level01 login |
| level01 | `gargoyle` daemon runs as `flag01` with credential in `argv[1]`; `/proc/<pid>/cmdline` is world-readable | `kooda7puivaav1idi4f57q8iq0` | **[OK]** verified via level02 login |
| level02 | `kourier` - credential in cleartext in `.rodata` | `qi0mauch9ahksha8b6dfe3p0kq` | **[OK]** verified via level03 login |
| level03 | CMake `include()` injection via group-writable `burbclave` staging dir | `b209ea91ad7a5c2a0b0f4e195ca4` | **[OK]** verified via level04 login |
| level04 | M4 `esyscmd()` injection via group-writable `babel` template | `ne2searoevaevoem4ov4ar8ap` | **[OK]** verified via level05 login |
| level05 | WASI escape: `metaverse.wasm` is group-writable and `wasmtime --dir=/` preopens `/`; replacement module reads `home/flag05/.flag` as `flag05` | `viuaaale9huek52boumoomioc` | **[OK]** verified via level06 login |
| level06 | Setuid `raven` wrapper (`setresuid` -> `execl perl raven.pl`); group-writable `/etc/raven/raven.conf` feeds `loglevel_pattern` into `use re 'eval'`; `(?{ })` assertion executes code as `flag06` | `wizelohxamaiuiia2uinaes4a` | **[OK]** verified via level07 login; euid proof `uid=2006(flag06)` |
| level07 | Python "Validator" jail - `SHELL=/opt/snowcrash/level07/jail.py`; login works, escape not yet achieved | `fiumuikeil8rung8ahcuiperb` (not proven here) | **[?]** |
| level08 | *(public write-up: SUID binary filtering "token" filenames)* | `s5cAhoAfNT9GrgqykhZavyBg9` (not proven here) | **[?]** |
| level09 | *(public write-up: `char[i] + i` cipher)* | `s19q3m3u4toaequegh8ahpicel` (not proven here) | **[?]** |
| level10 | *(public write-up: TOCTOU `access()`/`open()`; subject says binary protocol)* | `g457ws0du8osi4t4tlea00cxe` (not proven here) | **[?]** |

**Mandatory part: 7/11 verified on this VM** (level00 -> level06). The values
for level07 -> level10 were copied from public write-ups and have **not** been
reproduced here; they are claims only until confirmed by a login or by reading
the flag on the VM.

## Bonus

| Level | Vector | Flag | Status |
|-------|--------|------|--------|
| bonus01 | - | - | [ ] |
| bonus02 | - | - | [ ] |
| bonus03 | - | - | [ ] |
| bonus04 | - | - | [ ] |
| bonus05 | - | - | [ ] |

## Notes on verification

**level06** - proven with real output. `/opt/snowcrash/level06/raven` is a
setuid ELF (strings: `setresuid`, `execl`, `/usr/bin/perl`,
`/opt/snowcrash/level06/raven.pl`, `raven_wrapper.c`). `/etc/raven/raven.conf`
is `-rw-rw-r-- root raven` and `level06` is in group `raven`. Writing a
`loglevel_pattern` containing `(?{ system(...) })` and running the binary made
the payload execute with `uid=2006(flag06)`; `/home/flag06/.flag` (26 bytes,
`r--------`) was then read. Value accepted as the `level07` password.

**level05** - recovered from this VM via the WASI preopen (`--dir=/`); the
older `cron` / `openarenaserver` path does not exist here.

**level04** - `cat /tmp/flag04.txt` printed the flag; `/home/flag04/.flag` is
26 bytes, consistent with a 25-character value.

**level03** - injected `build.cmake` printed `uid=2003(flag03)`; flag read from
`/tmp/flag03.txt`; accepted as the `level04` password.

**level00** - `strings` on the SUID `hiro` exposes the credential in a custom
ELF section `.flag_data`: `>@f2av5il02puano7naaf6adaf3a`; the leading `>@` are
neighbouring bytes, not ciphertext. `hiro`'s restricted shell is a
**simulator**: no `system`/`exec`/`popen` imports, and every "command output"
(including the claim that `.flag` is 32 bytes) is a hardcoded string constant.

**level01** - credential observed in `/proc/<pid>/cmdline` of `gargoyle`, a
process running as `flag01`.

## Next

level07: read `/opt/snowcrash/level07/jail.py`, map the Validator's command
grammar, escape it, read `/home/flag07/.flag`, then verify with a `level08`
login.
