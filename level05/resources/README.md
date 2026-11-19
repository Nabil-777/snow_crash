# level05 - WASI filesystem escape

## Flag claimed

`viuaaale9huek52boumoomioc`

## Verification status: UNVERIFIED - treat as suspect

This value was **never read from the VM**. In the transcript it was produced by
the assistant from a web search, for an older version of this challenge that
used `cron` (`/var/mail/level05`) and `/opt/openarenaserver/`. Attempting the
documented exploit failed on this VM:

```
cat: /var/mail/level05: No such file or directory
-bash: /opt/openarenaserver/getflag05: No such file or directory
```

This VM uses `metaverse.service` + `metaverse.timer` and a WASM module instead.
The flag value happens to be 26 characters like the rest, which is consistent
with either conclusion - it proves nothing.

**Do not submit this flag until it has been obtained from the VM.**

## Confirmed facts about this VM's version

- `metaverse.service`: `Type=oneshot`, `User=flag05`,
  `ExecStart=/usr/local/bin/wasmtime --dir=/ /opt/snowcrash/level05/metaverse.wasm`
- `metaverse.timer`: `OnUnitActiveSec=30s`
- `/opt/snowcrash/level05/` is `drwxrwxr-x root:metaverse`
- `metaverse.wasm` is `-rw-rw-r-- root:metaverse` -> level05 can overwrite it
- `level05` groups: `1008(level05),986(metaverse),1001(levelgroup)`
- `wasmtime`, `wat2wasm`, `wasm2wat` present; `clang` / `wasm-ld` absent

## Root cause

`wasmtime --dir=/` preopens the whole filesystem as fd 3 with full read/write
capability, and the module file itself is group-writable. That is arbitrary
file read/write as `flag05`.

## Where the previous attempt failed

A replacement module was compiled and deployed, but `/tmp/flag05` was never
created. The module used **absolute** paths (`/home/flag05/.flag`). WASI
`path_open` takes a path **relative** to the preopened fd - with `--dir=/`,
the path must be `home/flag05/.flag`. An absolute path fails with
`ENOTCAPABLE`. A wrong `path_len` (19 instead of 17) compounded it.

The corrected module is in `resources/exploit.wat`.

## Next steps

1. Sanity-test the plumbing on a path level05 can read:

```bash
sed 's|home/flag05/.flag|etc/hostname|; s|i32.const 17)|i32.const 12)|' \
  exploit.wat > /tmp/test.wat
wat2wasm /tmp/test.wat -o /tmp/test.wasm
wasmtime --dir=/ /tmp/test.wasm
cat /tmp/flag05
```

2. Build and deploy the real module, wait ~30s, read `/tmp/flag05`.
3. `journalctl -u metaverse.service` - stdout is echoed there as a fallback.

Note: testing the real path by hand as `level05` will always fail with `EACCES`
(`/home/flag05` is `drwxr-x--- flag05 flag05`). Only the service, which runs as
`flag05`, can read it.

