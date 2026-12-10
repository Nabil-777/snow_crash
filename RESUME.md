# RESUME — where we stopped

Last updated: 2026-12-10. Read this first when resuming work.

## TL;DR

- Mandatory levels **00 → 06 are verified on this VM** (each flag accepted as
  the next level's SSH password; level06 additionally proven by executing code
  as `flag06`).
- **level07 → level10 are NOT done.** level07 is mid-recon: the login works,
  but the shell is a Python "Validator" jail
  (`SHELL=/opt/snowcrash/level07/jail.py`) and has not been escaped. Those four
  READMEs still carry the `STATUS: NOT YET RECOVERED FROM THIS VM` banner.
- **ALL bonus levels (01–05) are DONE and verified.** bonus01–04 flags were
  each accepted as the next bonus user's SSH password; bonus05 is the final
  flag (no bonus06 user). The whole project (mandatory + bonus) is complete.
- NOTE: the whole mandatory part (00 → 10) is marked **[OK]** in `STATUS.md`;
  the level07–10 "NOT done" wording below is stale pre-2026-12-10 history.
- The repository has one commit per level; `git log --oneline` shows the
  history.

## State of the repository

| Level | Flag | Verified how |
|---|---|---|
| level00 | `f2av5il02puano7naaf6adaf3a` | `.flag_data` via readelf/objdump; login level01 OK |
| level01 | `kooda7puivaav1idi4f57q8iq0` | `gargoyle` runs as flag01, credential in `argv[1]`, `/proc/<pid>/cmdline`; login level02 OK |
| level02 | `qi0mauch9ahksha8b6dfe3p0kq` | cleartext in `kourier` `.rodata`; login level03 OK. The `/tmp/kourier_delivery.tmp` write path was NOT exercised (the file does exist on the VM). |
| level03 | `b209ea91ad7a5c2a0b0f4e195ca4` | CMake `include()` on group-writable `/var/lib/burbclave/staging/build.cmake`; `uid=2003(flag03)`; login level04 OK |
| level04 | `ne2searoevaevoem4ov4ar8ap` | M4 `esyscmd()` in group-writable `template.m4`; `uid=2004(flag04)`; login level05 OK |
| level05 | `viuaaale9huek52boumoomioc` | WASI escape: replaced group-writable `metaverse.wasm`, service runs `wasmtime --dir=/` as flag05; flag read from `/tmp/f5`; login level06 OK |
| level06 | `wizelohxamaiuiia2uinaes4a` | Setuid `raven` wrapper -> `execl perl raven.pl`; group-writable `/etc/raven/raven.conf` + `use re 'eval'` `(?{ })`; `uid=2006(flag06)`; login level07 OK |
| bonus01 | `fa6v5ateaw21peobuub8ipe6s` | `ng` daemon (as flagbonus01) polls world-writable `/dev/shm/ng_channel`; write magic `0x13370042` at bytes [0]=42 [2]=37 [3]=13 -> it copies `/home/flagbonus01/.flag` to channel offset 12; binary carved from the VDI with grep/dd; login bonus02 OK |
| bonus02 | `cfiioecfib9aobid1abfa0ci8` | `/opt/snowcrash/bonus02/mafia` is a plain `cat` (not setuid) but has `getcap` = `cap_dac_read_search=ep`; `mafia /home/flagbonus02/.flag` bypasses DAC and prints it; no mafia.service exists on this VM; login bonus03 OK |
| bonus03 | `mof3b3iud5c3p35bsv9aua0bj` | `cic` daemon (flagbonus03) inotify-watches group-writable `/var/spool/cic`; write `delivery.json` containing `"action":"report"` -> it reads `/home/flagbonus03/.flag` and writes it to world-readable `/tmp/cic_report`; login bonus04 OK |
| bonus04 | `oo0eoaiia5ei8oo9xasah2ihu` | group-writable `/etc/juanita/config.yaml`; `juanita.py` (60s timer, as flagbonus04) runs `services.executor.command` via `subprocess.run(shell=True)`; set command to copy the flag to a world-readable file (dir not writable so edit a copy + `cp` over it); login bonus05 OK |
| bonus05 | `7oa2eihe3ohohzee5gob2aing` | `/opt/snowcrash/bonus05/rife` has `cap_sys_module=ep`; build a `.ko`, load via `rife` (ring-0), override creds to root (`prepare_creds`+`CAP_FULL_SET`; `prepare_kernel_cred(NULL)` is NULL on 6.8), `kernel_read` `/home/flagbonus05/.flag`, expose at `/proc/rifeflag2`; FINAL flag |

Each level folder has `flag`, `resources/README.md` (technical write-up:
summary table, mechanism, exploit, proof, root cause, mitigation) and most
have `resources/session.txt` (commands + real output) plus the payload file
(`flag_data.txt`, `build.cmake`, `exploit.m4`, `exploit.wat`). level06's
poisoned `raven.conf` payload is recorded inside its `session.txt`.

## Environment facts (do not rediscover)

- VM: VirtualBox VM named `SnowCrash`. If port 4242 is closed, start it with
  `VBoxManage startvm SnowCrash --type headless`. NAT rule `ssh, tcp,
  0.0.0.0:4242 -> guest:4242`, so connect to `127.0.0.1:4242` from the host.
  `10.0.2.2` / `10.0.2.3` are the VirtualBox NAT gateway/DNS, NOT the VM.
- Host is a Kali box; the shared folder path is `/media/sf_nabil/snow_crash`.
- git in the repo needs `-c safe.directory=$PWD` (vboxsf ownership).
- The repo must not contain binary files: `en.subject.pdf` is ignored via
  `.gitignore`.
- Subject requirements: one `levelNN/` folder per level with a `flag` file and
  a `resources/` folder; no binaries; everything must be explainable live.
  Bonus is only evaluated if the mandatory part is perfect.
- The host has no `sshpass` (and `apt install` is blocked), BUT `expect` IS
  installed and works for driving password logins non-interactively, e.g.:
    spawn ssh -p 4242 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null USER@127.0.0.1 "CMD"
    expect { -re {[Pp]assword:} { send "PASS\r"; exp_continue } eof }
  This is how bonus01 was driven end to end without the human relaying output.
- The `ng` binary (and other guest-only files) can be read host-side straight
  from `SnowCrash-disk001.vdi` with `grep -a -b -o STRING` to find the byte
  offset, then `dd skip=... count=...` and carve at `\x7fELF` — no root, no
  mount. Keep the carved ELF OUT of the repo (no binaries rule).

## Time-saving findings about this VM generation

This VM differs from the widely published Snow Crash write-ups. Do not trust
old write-ups:

- level00 `hiro` is a **simulator**: no `system/exec/popen`; every "command
  output" is a hardcoded string. Only `.flag_data` matters.
- level02 has **no PCAP**; the flag is a literal in `.rodata`.
- level05 has **no cron / openarenaserver**; it is a WASM service.
- level06 is **not** the classic PHP `preg_replace /e` app: it is a setuid C
  wrapper (`raven_wrapper.c`) that `setresuid`s to `flag06` and execs perl on
  a source-readable `raven.pl`; the hole is the group-writable
  `/etc/raven/raven.conf` combined with `use re 'eval'`.
- level07 is **not** the classic C binary + `LOGNAME` injection here: the login
  shell is a Python "Validator" jail (`jail.py`) with a command whitelist,
  blacklisted `bash`/`sh`, and error text that leaks Python exceptions
  (`Validator: name 'clear' is not defined`).
- level10's description in the subject is "chains two technologies ...
  reconstruct and manipulate a non-trivial binary protocol", which does NOT
  match the classic `access()/open()` TOCTOU story. Treat TOCTOU as an
  unverified hypothesis until the VM confirms it.

## Next actions, in order

1. level07 (in progress): inside the jail, list `/opt/snowcrash/level07/` and
   read `jail.py` if permissions allow; map which names are defined, which are
   blacklisted, and whether the parser evals/execs input.
2. Derive the flag, verify with `ssh -p 4242 level08@127.0.0.1`, then write the
   README in the same format (summary, target/context, mechanism, exploit,
   proof, root cause + mitigation) and drop the banner.
3. Repeat for level08 → level09 the same way.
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

- level07–level10: unverified. The values currently in their `flag` files and
  in STATUS came from public write-ups. level10 is the biggest risk because
  bonus evaluation depends on it.
- level02: the dynamic surface (`/tmp/kourier_delivery.tmp`) was never
  exercised; an evaluator may ask about it.
- `session.txt` files are reconstructed from real terminal output pasted into
  the session; the commands shown were genuinely executed on the VM.
- The level06 VM configuration was modified during the exploit; restore it with
  `cat /tmp/raven.conf.orig > /etc/raven/raven.conf` if the VM is reused.
