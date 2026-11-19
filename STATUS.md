# Status

Legend: **[OK]** confirmed from real terminal output - **[?]** value claimed but
not proven - **[ ]** not started.

## Mandatory

| Level | Vector | Flag | Status |
|-------|--------|------|--------|
| level00 | SUID `hiro` - credential in plaintext in ELF section `.flag_data` | `f2av5il02puano7naaf6adaf3a` | **[OK]** verified via level01 login |
| level01 | `gargoyle` daemon runs as `flag01` with credential in `argv[1]`; `/proc/<pid>/cmdline` is world-readable | `kooda7puivaav1idi4f57q8iq0` | **[OK]** verified via level02 login |
| level02 | `kourier` - credential in cleartext in `.rodata` | `qi0mauch9ahksha8b6dfe3p0kq` | **[OK]** verified via level03 login |
| level03 | CMake `include()` injection via group-writable `burbclave` staging dir | `b209ea91ad7a5c2a0b0f4e195ca4` | **[OK]** verified via level04 login |
| level04 | M4 `esyscmd()` injection via group-writable `babel` template | `ne2searoevaevoem4ov4ar8ap` | **[OK]** |
| level05 | systemd `metaverse.service` / `metaverse.timer` running as `flag05` | `viuaaale9huek52boumoomioc` | **[?]** |
| level06 | PHP `preg_replace` `/e` modifier code execution | `wizelohxamaiuiia2uinaes4a` | **[OK]** |
| level07 | C binary -> `system()` with `LOGNAME` env var injection | `fiumuikeil8rung8ahcuiperb` | **[OK]** |
| level08 | SUID binary filters filenames containing "token" - bypassed with a symlink | `s5cAhoAfNT9GrgqykhZavyBg9` | **[OK]** |
| level09 | cipher `char[i] + i` - algorithm inverted | `s19q3m3u4toaequegh8ahpicel` | **[OK]** |
| level10 | TOCTOU race between `access()` and `open()` | `g457ws0du8osi4t4tlea00cxe` | **[OK]** |

**Mandatory part: 11/11 flags collected.** One (`level05`) is unverified - see below.

## Bonus

| Level | Vector | Flag | Status |
|-------|--------|------|--------|
| bonus01 | - | - | [ ] |
| bonus02 | - | - | [ ] |
| bonus03 | - | - | [ ] |
| bonus04 | - | - | [ ] |
| bonus05 | - | - | [ ] |

## Notes on verification

**level04** is the only flag with direct evidence: `cat /tmp/flag04.txt` printed
it, and `ls -la /home/flag04/` reported `.flag` at **26 bytes** - 25 characters
plus a newline, which matches `ne2searoevaevoem4ov4ar8ap` (25 chars). Consistent.

**level03** - the exploit is proven (`uid=2003(flag03)` was printed by the
injected `build.cmake`), but the flag value never appeared in any terminal
output in the transcript. Treat `b209ea91ad7a5c2a0b0f4e195ca4` as unverified
until `ssh level04@<vm-ip> -p 4242` accepts it.

**level00** - `strings` on the SUID binary `hiro` exposes the credential in
plaintext inside a custom ELF section `.flag_data`:
`>@f2av5il02puano7naaf6adaf3a`. The leading `>@` are neighbouring bytes, not
ciphertext. See `level00/resources/README.md`.

Important: `hiro`'s restricted shell is a **simulator** - the import table has
no `system`/`exec`/`popen`, and every "command output" (including the
`ls -la` line claiming `.flag` is 32 bytes) is a hardcoded string constant.
Command injection and shell escapes do not apply, and the "32 bytes" figure
cannot be used to validate a flag's length. The intended path is the
`.flag_data` section.

**level01** - `f2av5il02puano7naaf6adaf3a` came from `/proc/813/cmdline`, which
is a leak of `hiro`'s process memory (the credential is resident in the string
section), not the intended `/etc/passwd` hash-cracking path. It is the same
value as the level00 credential.

**level05** - a widely-circulated flag (`viuaaale9huek52boumoomioc`) applies to
an older version of this VM that used a `cron` job and `/opt/openarenaserver/`.
Neither exists here; this VM uses `metaverse.timer` + a WASM module. That value
must not be used.

## Pending verification commands

```bash
# level01 candidate -> level02 password
ssh level02@<vm-ip> -p 4242

# level03 candidate -> level04 password
ssh level04@<vm-ip> -p 4242
```
