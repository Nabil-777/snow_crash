# level09 — SUID binary static token inspection (reverse engineering)

## 1. Summary

| | |
|---|---|
| **Target** | `/opt/snowcrash/level09/da5id` — setuid `flag09`, mode `4750` |
| **Interface** | CLI argument: `/opt/snowcrash/level09/da5id <token>` |
| **Vulnerability** | Hardcoded comparison secret stored in plaintext inside `.rodata` |
| **Executed as** | `flag09` — `uid=2009(flag09)` |
| **Credential recovered** | `s19q3m3u4toaequegh8ahpicel` (password for `level10`) |

---

## 2. Recon

Connecting to `level09`:
```
$ ssh -p 4242 level09@127.0.0.1
Password: s5cAhoAfNT9GrgqykhZavyBg9
level09@snowcrash:~$ id
uid=1010(level09) gid=1012(level09) groups=1012(level09),1001(levelgroup),4008(da5id)
```

The home directory contains a hint:
```
$ cat ~/README
Da5id saw something he shouldn't have.
```

The target in `/opt/snowcrash/level09/`:
```
-r-sr-x---  1 flag09 da5id 16896 Jun  9 19:03 da5id
```

The file `da5id` is a 64-bit ELF executable with the SetUID bit set for `flag09`, and is group-executable by `da5id` (which `level09` belongs to).

---

## 3. Vulnerability Analysis

Running the binary without arguments outputs:
```
Usage: /opt/snowcrash/level09/da5id <token>
```

Inspecting the executable headers and sections with `readelf -x .rodata /opt/snowcrash/level09/da5id` reveals the validation strings and static data:
```
Hex dump of section '.rodata':
  0x00002000 01000200 55736167 653a2025 73203c74 ....Usage: %s <t
  ...
  0x00002040 0a006368 65636b69 6e672062 79746520 ..checking byte 
  0x00002050 25642e2e 2e0a0061 63636570 74656420 %d.....accepted 
  ...
  0x000020c0 45505445 442e0a46 6c61673a 2025730a EPTED..Flag: %s.
  ...
  0x00002130 0a000000 00000000 49686561 72747077 ........Iheartpw
  0x00002140 6e616765 00000000 00000000 00004e40 nage..........N@
```

At offset `0x2138` in the read-only data section (`.rodata`), the plaintext string `Iheartpwnage\0` is stored directly (associated with the internal symbol `secret.0`).

When provided as the token, the program validates each character sequentially:
```
checking byte 0...
...
checking byte 11...
TOKEN ACCEPTED.
```
Upon successful comparison, the binary uses its `flag09` privileges to open `/home/flag09/.flag` and prints its contents.

---

## 4. Exploit

Execute the SUID binary supplying the discovered secret string:
```bash
/opt/snowcrash/level09/da5id Iheartpwnage
```

---

## 5. Proof of Execution

```
level09@snowcrash:~$ /opt/snowcrash/level09/da5id Iheartpwnage
checking byte 0...
checking byte 1...
checking byte 2...
checking byte 3...
checking byte 4...
checking byte 5...
checking byte 6...
checking byte 7...
checking byte 8...
checking byte 9...
checking byte 10...
checking byte 11...
TOKEN ACCEPTED.
Flag: s19q3m3u4toaequegh8ahpicel
```

The flag is:
```
s19q3m3u4toaequegh8ahpicel
```

Validating login for `level10`:
```bash
ssh -p 4242 level10@127.0.0.1
# Password: s19q3m3u4toaequegh8ahpicel
level10@snowcrash:~$ id
uid=1011(level10) gid=100(users) groups=100(users),1001(levelgroup),1013(level10)
```

---

## 6. Root Cause and Mitigation

- **Root Cause:** Secrets embedded statically within compiled binaries are not secure and can be trivially discovered through static binary analysis (`strings`, `objdump`, `readelf`).
- **Mitigation:**
  - Avoid embedding sensitive credentials directly in source or compiled code.
  - Rely on secure key derivation, cryptographic authentication protocols, or access control tokens stored outside world-readable binary images.
