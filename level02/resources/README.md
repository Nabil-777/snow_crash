# level02 — `kourier`: credential present in cleartext in the binary

## 1. Summary

| | |
|---|---|
| **Target** | `/opt/snowcrash/level02/kourier` |
| **Permissions** | `-rwxr-xr-x root root` (26696 bytes, ELF64, not stripped) |
| **Finding** | The `level03` credential is present as cleartext in `.rodata` |
| **Credential recovered** | `qi0mauch9ahksha8b6dfe3p0kq` |

The level02 README hint is:

```
A Kourier never loses a package. Even after delivery.
```

## 2. What the binary is

`kourier` is a package-delivery routing daemon. Its symbols describe a
delivery pipeline:

```
parse_config_line     load_routing_config
parse_manifest_line   load_manifest
compute_digest        sign_package        verify_package
build_delivery_proof  build_route_table   select_zone
propagate_route_record  collect_zone_metrics
record_delivery       flush_completed      requeue_failed
daemonize
```

It daemonises (`fork`, `setsid`, `chdir`, `dup2`, `umask`, output to
`/dev/null`) and writes through `syslog`. Runtime paths referenced in
`.rodata`:

```
/etc/kourier/routing.conf
/var/run/kourier_manifest.db
/tmp/kourier_delivery.tmp
```

The routing table is seeded with eight gateway zones
(`gw-north-01.internal` … `gw-hub-01.internal`).

## 3. The finding

`strings` on the binary exposes the credential directly, between the
`/tmp/kourier_delivery.tmp` filename and the `write %s: %s` error format:

```
$ strings -a /opt/snowcrash/level02/kourier | grep -n 'qi0'
qi0mauch9ahksha8b6dfe3p0kq
```

The value is a plain C string in `.rodata` — no obfuscation, no encryption,
no encoding. It sits among the neighbouring literals:

```
open %s: %s
qi0mauch9ahksha8b6dfe3p0kq
write %s: %s
```

This is the same failure mode as level00: a secret compiled into a
world-readable executable.

## 4. The second surface (not exercised)

The binary opens `/tmp/kourier_delivery.tmp` for writing. Since that path
lives in a world-writable directory, a symlink planted there before the
daemon runs is a plausible privilege-escalation vector if the daemon executes
with a higher-privileged identity. This was **not** exercised: the credential
was recovered statically from `.rodata` and the value was verified end to
end, so the dynamic path was left untested.

## 5. Verification

The recovered value was accepted as the SSH password for `level03`, confirming
that `qi0mauch9ahksha8b6dfe3p0kq` is the `flag02` credential.

```bash
$ ssh -p 4242 level03@<vm-ip>
# password: qi0mauch9ahksha8b6dfe3p0kq
level03@snowcrash:~$
```

## 6. Root cause and mitigation

- **Root cause:** the credential was embedded in the compiled binary at build
  time instead of being delivered at runtime from a protected source.
- **Mitigation:** keep secrets out of source and build artifacts. Deliver them
  through a file mode `0400` owned by the service account, an environment file
  readable only by that account, or a secret manager; rotate any credential
  that has shipped inside a binary.
