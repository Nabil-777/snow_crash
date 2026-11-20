# level08 — Black Sun binary protocol state machine bypass

## 1. Summary

| | |
|---|---|
| **Target** | `/opt/snowcrash/level08/blacksun` — daemon running as `flag08` |
| **Interface** | UNIX domain socket `/run/blacksun/blacksun.sock` (mode `0660`, group `blacksun`) |
| **Source available** | `/opt/snowcrash/level08/blacksun.c` (readable by `level08`) |
| **Vulnerability** | Logical flaw in macro `CHECK_STATE` leading to state machine bypass |
| **Executed as** | `flag08` (service running with flag read privileges) |
| **Credential recovered** | `s5cAhoAfNT9GrgqykhZavyBg9` (password for `level09`) |

---

## 2. Recon

Logging in as `level08`:
```
uid=1009(level08) gid=1011(level08) groups=1011(level08),1001(levelgroup),4007(blacksun)
```

The directory `/opt/snowcrash/level08/` contains:
```
-rwxr-x---  1 flag08 blacksun 17392 Jun  9 19:03 blacksun
-rw-r-----  1 root   level08  11736 Jun  9 19:03 blacksun.c
```

Process inspection shows the daemon running under user `flag08`:
```
flag08   625  0.0  0.0  2680 1596 ?  Ss  17:33  0:00 /opt/snowcrash/level08/blacksun
```

The daemon listens on UNIX domain stream socket `/run/blacksun/blacksun.sock`, which has group ownership `blacksun` and permissions `0660`, allowing `level08` to establish connections.

---

## 3. Protocol Architecture & The Flaw

The daemon implements a binary state machine: `STATE_INIT (0)` -> `STATE_AUTH (1)` -> `STATE_ADMIN (2)`.

Each message requires an 8-byte fixed header:
```c
typedef union {
    uint8_t raw[8];
    struct {
        uint8_t  version : 3;
        uint8_t  state   : 2;
        uint8_t  cmd     : 3;
        uint32_t length;          /* payload length, little-endian */
        uint16_t checksum;        /* simple XOR-16 over payload     */
    } __attribute__((packed)) fields;
} msg_header_t;
```

State validation before command handling relies on the macro `CHECK_STATE`:
```c
#define CHECK_STATE(ctx, required)                                      \
    ( ((required) == STATE_ADMIN)                                       \
        ? ((ctx)->state >= STATE_AUTH)                                  \
        : ((ctx)->state == (required)) )
```

### The Logic Bug
When checking whether the connection has privilege for `CMD_ADMIN` (`required == STATE_ADMIN`):
- The macro checks: `(ctx)->state >= STATE_AUTH`.
- It does **not** require `(ctx)->state == STATE_ADMIN`.
- Initiating a session and sending `CMD_HELLO` (cmd `0`, magic `0xDEAD`) moves `ctx->state` from `STATE_INIT` to `STATE_AUTH`.
- Because `STATE_AUTH >= STATE_AUTH` is true, the subsequent `CMD_ADMIN` request is accepted directly without requiring authentication or the key `/etc/blacksun/auth.key` (`CMD_AUTH`).

When `CMD_ADMIN` is executed, the daemon reads `/home/flag08/.flag` and returns:
```
ACCESS GRANTED\nFLAG=<content>\n
```

---

## 4. Exploit

The exploit client (`client.py`):
1. Connects to `/run/blacksun/blacksun.sock`.
2. Sends `CMD_HELLO` (version=1, state=0, cmd=0, payload `0xDEAD`, XOR-16 checksum). Receives `HELLO OK`.
3. Sends `CMD_ADMIN` (version=1, state=1, cmd=2, length=0, checksum=0).
4. Receives `ACCESS GRANTED` and the flag token.

---

## 5. Proof of Execution

```
level08@snowcrash:~$ ./resources/client.py
[+] HELLO Response: HELLO OK
[+] ADMIN Response:
ACCESS GRANTED
FLAG=s5cAhoAfNT9GrgqykhZavyBg9
```

Validating login for `level09`:
```bash
ssh -p 4242 level09@127.0.0.1
# Password: s5cAhoAfNT9GrgqykhZavyBg9
level09@snowcrash:~$ id
uid=1010(level09) gid=1012(level09) groups=1012(level09),1001(levelgroup),4008(da5id)
```

---

## 6. Root Cause and Mitigation

- **Root Cause:** A flawed ternary comparison in `CHECK_STATE` relaxed the required state check for admin commands from `== STATE_ADMIN` to `>= STATE_AUTH`.
- **Mitigation:**
  Fix the macro comparison to strictly require `STATE_ADMIN`:
  ```c
  #define CHECK_STATE(ctx, required) ((ctx)->state == (required))
  ```
