# level03 - CMake include() injection

## Mechanism
`/opt/snowcrash/level03/CMakeLists.txt` reads `/etc/burbclave/burbclave.conf`,
extracts `runtime_base` and `workspace`, then:

```cmake
string(CONCAT RESOLVED_BUILD_PATH "${RUNTIME_BASE}" "/" "${WORKSPACE_NAME}")
include(${RESOLVED_BUILD_PATH}/build.cmake)
```

## Why it works
- `level03` is in the `burbclave` group.
- `/var/lib/burbclave/staging` is `drwxrwxr-x root:burbclave` -> group-writable.
- The config resolves to `runtime_base=/var/lib/burbclave`, `workspace=staging`.
- Therefore `include()` executes `/var/lib/burbclave/staging/build.cmake`,
  which we control, as user `flag03`.

## Proof the exploit worked
```
uid=2003(flag03) gid=2003(flag03) groups=2003(flag03),1002(flaggroup)
```

## Note
The config file itself is not readable (`cat /etc/burbclave/burbclave.conf`
-> Permission denied); the group-writable staging dir was the entry point.
