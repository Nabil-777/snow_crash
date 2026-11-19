# level01 — Credential disclosure via process command line

## 1. Summary

| | |
|---|---|
| **Target** | `/opt/snowcrash/level01/gargoyle` |
| **Permissions** | `-rwxr-xr-x root root` — not SUID, not SGID |
| **Attack surface** | `/proc/<pid>/cmdline` of a process owned by `flag01` |
| **Class** | Sensitive data exposure — credentials passed as command-line arguments |
| **Impact** | Any local user on the machine can read the `flag01` credential |
| **Credential recovered** | `kooda7puivaav1idi4f57q8iq0` (password for `level02`) |

## 2. Context

The level01 account owns a single readable file, a README, whose entire content
is a hint:

```
Gargoyles never stop collecting.
```

The relevant object is the binary `/opt/snowcrash/level01/gargoyle`. It is not
SUID — running it as `level01` grants no privilege — so the challenge cannot be
a privilege escalation through execution. The credential has to be obtained
from something the daemon *does* while it runs under the `flag01` identity.

## 3. Anatomy of the daemon

`gargoyle` is a real, dynamically linked ELF64 PIE executable (22 656 bytes,
not stripped) built with GCC 13.3.0 against glibc 2.34+. It behaves as a
long-running telemetry collector. The symbols encode the design:

```
register_channel            collect_peripheral_data
update_channel_loss         sensor_fuse_weighted
push_sensor_record          collection_stddev
build_telemetry_frame       frame_checksum
crypto_init                 crypto_encrypt_inplace
uplink_connect              uplink_keepalive
uplink_send_frame           establish_metaverse_uplink
telemetry_aggregate         snapshot_metrics
daemonize
```

The daemon lifecycle, read from the import table and the string table:

1. **Daemonisation** — `fork`, `setsid`, `chdir`, `dup2`, `umask`. The parent
   exits and the child continues detached from the controlling terminal.
2. **Redirection** — standard streams are pointed at `/dev/null`; the string
   `daemonize failed, continuing attached` is the fallback path.
3. **Camouflage** — `prctl` plus `setenv` with the values `kworker/0:1H` and
   `kworker`, so the process is presented to a casual reader as a kernel
   worker thread.
4. **Channel registration** — static channel descriptors are registered from
   `.rodata`:

   ```
   audio/ambient      video/360           motion/imu
   biometric/thermal  financial/realtime  social/proximity
   ```

5. **Collection loop** — sensor records are pushed, aggregated and reduced to
   a standard deviation (`collection_stddev`, `telemetry_aggregate`).
6. **Uplink** — an encrypted frame is built (`build_telemetry_frame`,
   `crypto_encrypt_inplace`) and sent over an uplink with retry and keepalive
   accounting:

   ```
   uplink: sent frame len=%d total_frames=%llu
   uplink: keepalive timeout after %lds
   uplink: max retries reached, resetting
   ```

7. **Spool and logging** — when the spool directory exists, the daemon writes
   `gargoyle.pid` and `channels.stat` into `/var/spool/gargoyle`, and records
   events through `syslog`:

   ```
   %s event=%s channels=%d fused_sd=%.4f
   metrics: rx=%llu drop=%llu bytes=%llu uplink_frames=%llu stddev=%.4f valid_ch=%d
   ```

   On this instance `/var/spool/gargoyle` does not exist, so no spool files
   are produced. This rules out the spool directory as the data source.

None of these paths expose the flag. The exposure happens one level lower —
in how the process was **started**.

## 4. The vulnerability

A process's command line is stored by the kernel in the process control block
and is published through `/proc/<pid>/cmdline` as a NUL-terminated argument
vector. On a default Linux installation, **`cmdline` is world-readable**:
the file mode is `-r--r--r--`. Ownership of the process (and therefore the
credential) does not restrict a reader's access; only files such as
`/proc/<pid>/fd` and `/proc/<pid>/environ`, which are owned by the process's
user, are protected.

The daemon on this system runs with `flag01`'s identity and was launched with
the credential as its first argument:

```
$ ps auxww | grep '[g]argoyle'
flag01  1061  S  /opt/snowcrash/level01/gargoyle kooda7puivaav1idi4f57q8iq0
```

Reading the raw vector (`cat -v` renders NUL as `^@`) makes the separation
unambiguous:

```
$ cat -v /proc/1061/cmdline
/opt/snowcrash/level01/gargoyle^@kooda7puivaav1idi4f57q8iq0^@
```

The kernel stored three arguments:

| Index | Value |
|---|---|
| `argv[0]` | `/opt/snowcrash/level01/gargoyle` |
| `argv[1]` | `kooda7puivaav1idi4f57q8iq0` |
| — | terminating NUL |

`argv[1]` is the `flag01` credential. It is **not** ciphertext, not an
encrypted frame and not derivable from the daemon's crypto routine: it is the
value the process owner handed to `execve` as an argument, and it is a secret
that should never have been passed that way.

The three observable probes match this analysis exactly:

| Probe | Result | Meaning |
|---|---|---|
| `cat /proc/1061/cmdline` | readable, shows arg | world-readable **by design** |
| `ls /proc/1061/fd` | Permission denied | fd table is protected by ownership |
| `cat /proc/1061/environ` | Permission denied | environment is protected by ownership |

The contrast is the point: the kernel protects the faithful secrets and leaves
the argv, which the developer chose to use for a secret, exposed.

## 5. Reproduction

```bash
# locate the daemon instance
ps auxww | grep '[g]argoyle'

# read its argument vector; NUL separators shown explicitly
cat -v /proc/<pid>/cmdline

# extract just the argument, one per line
tr '\0' '\n' < /proc/<pid>/cmdline

# credential obtained
kooda7puivaav1idi4f57q8iq0
```

Verification of the recovered value:

```bash
exit
ssh -p 4242 level02@<vm-ip>
# password: kooda7puivaav1idi4f57q8iq0
```

Access to `level02` confirms the credential belongs to `flag01`.

## 6. Root cause

The daemon is a legitimate long-running service. The defect is in the
interface chosen to hand it its secret at start-up:

- The credential is passed on the command line, where the kernel publishes it
  through `procfs` to every user on the system.
- The daemon's daemonisation and process-name camouflage give a false sense of
  concealment. Renaming the process to `kworker/0:1H` hides it from a
  superficial `ps` inspection but changes nothing about the contents of
  `cmdline`; a `ps auxww` with arguments expanded, or a direct `procfs` read,
  exposes the raw value.
- The process is kept alive indefinitely, so the exposure is not a short
  window but a permanent, persistent one.

## 7. Mitigation

1. **Never pass secrets as command-line arguments.** They are visible to every
   process on the host, are recorded in shell history and process accounting,
   and frequently end up in audit and monitoring systems.
2. **Deliver credentials out-of-band.** Read them from a file whose mode is
   `0400` and owned by the service account, from a protected environment file
   readable only by that account, or from a secret store.
3. **Reduce procfs exposure** for consolidated deployments: mount `/proc`
   with `hidepid=2` (`proc /proc proc defaults,hidepid=2 0 0`) so that
   processes of other users are not enumerable, and confine services with
   systemd hardening directives such as `ProtectProc=invisible`,
   `ProcSubset=pid` and a restrictive `CapabilityBoundingSet`.
4. **Run untrusted or low-value services under an account that holds no
   secrets**, so that in the event of an argv leak the exposure is limited to
   data the service is allowed to use anyway.

## 8. Evaluation notes

- The behaviour is deterministic and reproducible: the daemon is long-lived
  and keeps the argument resident for the lifetime of the machine boot.
- The exploit requires no special tooling — `procfs`, `ps` and `tr` are
  present on the stock image.
- The mechanism was verified end to end: the value read from `cmdline` was
  accepted as the SSH password for `level02`.
