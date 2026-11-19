# level01 - `gargoyle`: credential leaked through the daemon's argv

## Target

```
/opt/snowcrash/level01/gargoyle    -rwxr-xr-x  root root  22656
```

Not SUID. The credential does not come from reading `/home/flag01/.flag`
directly; it is leaked by a long-running daemon that holds it in its own
command line.

## Mechanism

`gargoyle` is a real ELF daemon (not a simulator like `hiro`):

- `fork` + `setsid` + `chdir` + `dup2` + redirection to `/dev/null`
- `prctl` + `setenv` - it disguises itself in the process list
- starts a collection loop over peripherals (`audio/ambient`, `video/360`,
  `motion/imu`, `biometric/thermal`, `financial/realtime`, `social/proximity`)
- keeps a `TOKEN` and a `crypto_encrypt_inplace()` path in its code
- writes to `/var/spool/gargoyle` when that directory exists

A process belonging to **`flag01`** stays alive:

```
flag01  1061  S  17:40  /opt/snowcrash/level01/gargoyle kooda7puivaav1idi4f57q8iq0
```

`/proc/<pid>/cmdline` is readable by every local user, whatever the process
owner is. The daemon was started with the credential as `argv[1]`, so:

```bash
cat -v /proc/1061/cmdline
```

```
/opt/snowcrash/level01/gargoyle^@kooda7puivaav1idi4f57q8iq0^@
```

`^@` is the NUL separator between argv entries, so the reconstructed argv is:

```
argv[0] = /opt/snowcrash/level01/gargoyle
argv[1] = kooda7puivaav1idi4f57q8iq0
```

## Why the rest of the process is closed

- `/proc/1061/fd` -> **Permission denied** (owned by `flag01`)
- `/proc/1061/environ` -> **Permission denied**

Only `cmdline` is exposed. This confirms the leak is specifically the argv
surface - no environment read, no fd read.

## Verified

`kooda7puivaav1idi4f57q8iq0` accepted as the SSH password for `level02`.

## Note

An earlier note in this repository treated this value as an unintended shortcut.
It is not: the daemon holding an unprivileged credential in its argv and leaving
`/proc/<pid>/cmdline` world-readable *is* the intended surface for this level.
