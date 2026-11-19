# RESUME — where we stopped

Last updated: 2026-11-19. Read this first when resuming work.

## TL;DR

- Mandatory levels **00 → 05 are fully verified** (each flag accepted as the
  next level's SSH password; level05 flag additionally read from the VM).
- **level06 → level10 are NOT done.** Those READMEs carry a
  `STATUS: NOT YET RECOVERED FROM THIS VM` banner; do not present them as
  verified.
- **Bonus01 → bonus05 are NOT started.** Empty folders, `resources/.gitkeep`
  only.
- The repository has commits; `git log --oneline` shows the history.

## State of the repository

| Level | Flag | Verified how |
|---|---|---|
| level00 | `f2av5il02puano7naaf6adaf3a` | `.flag_data` via readelf/objdump; login level01 OK |
| level01 | `kooda7puivaav1idi4f57q8iq0` | `gargoyle` runs as flag01, credential in `argv[1]`, `/proc/<pid>/cmdline`; login level02 OK |
| level02 | `qi0mauch9ahksha8b6dfe3p0kq` | cleartext in `kourier` `.rodata`; login level03 OK. The `/tmp/kourier_delivery.tmp` write path was NOT exercised. |
| level03 | `b209ea91ad7a5c2a0b0f4e195ca4` | CMake `include()` on group-writable `/var/lib/burbclave/staging/build.cmake`; `uid=2003(flag03)`; login level04 OK |
| level04 | `ne2searoevaevoem4ov4ar8ap` | M4 `esyscmd()` in group-writable `template.m4`; `uid=2004(flag04)`; login level05 OK |
| level05 | `viuaaale9huek52boumoomioc` | WASI escape: replaced group-writable `metaverse.wasm`, service runs `wasmtime --dir=/` as flag05; flag read from `/tmp/f5` |

Each level folder has `flag`, `resources/README.md` (technical write-up:
summary table, mechanism, exploit, proof, root cause, mitigation) and most
have `resources/session.txt` (commands + real output) plus the payload file
(`flag_data.txt`, `build.cmake`, `exploit.m4`, `exploit.wat`).

## Environment facts (do not rediscover)

- VM: VirtualBox VM named `SnowCrash`, running; NAT rule `ssh, tcp,
  0.0.0.0:4242 -> guest:4242`, so connect to `127.0.0.1:4242` from the host.
  `10.0.2.2` / `10.0.2.3` are the VirtualBox NAT gateway/DNS, NOT the VM.
- Host is a Kali box; the shared folder path is `/media/sf_nabil/snow_crash`.
- git in the repo needs `-c safe.directory=$PWD` (vboxsf ownership).
- The repo must not contain binary files: `en.subject.pdf` is ignored via
  `.gitignore`.
- Subject requirements: one `levelNN/` folder per level with a `flag` file and
  a `resources/` folder; no binaries; everything must be explainable live.
  Bonus is only evaluated if the mandatory part is perfect.

## Time-saving findings about this VM generation

This VM differs from the widely published Snow Crash write-ups. Do not trust
old write-ups:

- level00 `hiro` is a **simulator**: no `system/exec/popen`; every "command
  output" is a hardcoded string. Only `.flag_data` matters.
- level02 has **no PCAP**; the flag is a literal in `.rodata`.
- level05 has **no cron / openarenaserver**; it is a WASM service.
- level10's description in the subject is "chains two technologies ...
  reconstruct and manipulate a non-trivial binary protocol", which does NOT
  match the classic `access()/open()` TOCTOU story. Treat TOCTOU as an
  unverified hypothesis until the VM confirms it.

## Next actions, in order

1. Connect: `ssh -p 4242 level06@127.0.0.1` with
   `viuaaale9huek52boumoomioc`.
2. level06 recon:
   ```bash
   id
   cat ~/README
   ls -la ~
   ls -la /opt/snowcrash/level06/ 2>&1
   find / -perm -4000 -group level06 2>/dev/null
   ```
   Record real output, derive the flag, verify with
   `ssh -p 4242 level07@127.0.0.1`, then write the README in the same format
   (keep the existing sections: summary, target/context, mechanism, exploit,
   proof, root cause + mitigation) and drop the banner.
3. Repeat for level07 → level09 the same way.
4. level10: identify the service and the wire protocol before assuming any
   exploit. Redo the README from scratch if the TOCTOU hypothesis fails.
5. Bonus01 → bonus05 only after the mandatory part is perfect. The first
   bonus password is **not** the level10 flag (stated in the subject).
6. Optional cleanup: remove `bonus*/flag` placeholder files (currently
   `UNSOLVED - replace with the real flag once recovered`); keep
   `resources/.gitkeep`.
7. Keep committing after each level with a message naming the level and the
   mechanism.

## Open risks

- level02: the dynamic surface (`/tmp/kourier_delivery.tmp`) was never
  exercised; an evaluator may ask about it.
- level06–10: unverified. The single biggest risk is level10, because bonus
  evaluation depends on it.
- `session.txt` files are reconstructed from real terminal output pasted into
  the session; the commands shown were genuinely executed on the VM.
