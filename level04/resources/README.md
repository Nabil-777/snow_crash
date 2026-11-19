# level04 - M4 esyscmd() injection

## Mechanism
`/var/lib/babel/templates/template.m4` is an M4 template rendered by
`babel.service` (a systemd timer firing roughly every 53s, running as `flag04`).

## Why it works
- `level04` is in the `babel` group.
- `/var/lib/babel/templates/` is `drwxrwxr-x root:babel` -> group-writable.
- `template.m4` is `-rw-rw-r-- root:babel` -> group-writable.
- M4 exposes `esyscmd()`, which shells out during macro expansion.
- Anything appended to the template runs as `flag04` on the next timer tick.

## Proof the exploit worked
```
uid=2004(flag04) gid=2004(flag04) groups=2004(flag04),1002(flaggroup)
```
