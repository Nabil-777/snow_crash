# level00 - `hiro` (SUID flag00) and its baked-in restricted shell

## Target

```
/opt/snowcrash/level00/hiro     -rwsr-x---  flag00:level00  12288
/home/flag00/.flag              -r--------  flag00:flag00
```

`hiro` is SUID **flag00** and group-executable by `level00`, which is us.
`.flag` is `0400 flag00` - not readable directly.

## The restricted shell is a SIMULATOR, not a real shell

The import table contains no `system`, no `exec*`, no `popen`, no `fork`:

```
fgets snprintf strncpy fflush difftime fopen getpwuid getgrnam usleep
getpid strftime atoi strcspn fprintf localtime getgid fclose memset
fputc fputs __isoc99_sscanf getuid getegid fwrite strcmp strncmp
geteuid exit
```

Every "command output" is a hardcoded string constant in `.rodata`:

```
total 12
drwxr-x--- 2 flag00 flag00 4096 Jan 1 00:00 .
drwxr-xr-x 22 root root 4096 Jan 1 00:00 ..
-r-------- 1 flag00 flag00 32 Jan 1 00:00 .flag
-rwsr-x--- 1 flag00 level00 12288 Jan 1 00:00 hiro
cat: permission denied
sudo: sorry, you must have a tty to run sudo
su: Authentication failure
GNU bash, version 4.2.37 (x86_64-pc-linux-gnu)
Type 'help' to see this list
%s: command not found
```

`GNU bash, version 4.2.37` is bash's *own* `--version` string, embedded in a C
program. The binary impersonates bash; it does not spawn it.

**Consequence:** command injection through `;`, `|`, `$()`, `&&` cannot work.
There is no command to inject into - the whitelist is a `strcmp`/`strncmp`
against literals and the response is `fputs` of a literal.

**Consequence for the "32 bytes" reading:** that `32` is a string constant, not
the real file size. It must not be used to validate a candidate flag's length.

## Where the data actually lives

A custom ELF section `.flag_data` holds the credential in **plaintext**:

```
>@f2av5il02puano7naaf6adaf3a
```

The leading `>@` are two neighbouring bytes in the section header/padding, not
ciphertext. No ROT13, no XOR.

```bash
objdump -s -j .flag_data /opt/snowcrash/level00/hiro
readelf -x .flag_data /opt/snowcrash/level00/hiro
strings -a -t x /opt/snowcrash/level00/hiro | grep f2av
```

## Secondary surface (unverified)

`parse_policy_file` reads `/etc/snowcrash/hiro.conf` using `sscanf`
`%63[^=]=%127s` (i.e. `key=value`). Known keys:

```
version  max_retries  session_timeout  rate_limit  audit_enabled  log_path
```

`check_policy_version` -> `error: policy version mismatch`.

Audit records go to `log_path` (default `/var/log/snowcrash/hiro.log`) in the
form `%s seq=%u uid=%d euid=%d gid=%d user=%s term=%s retries=%d event=%s`.

If `/etc/snowcrash/hiro.conf` is writable by `level00`, that is a
config-injection vector - the same pattern as level03 (`include()`) and level04
(`esyscmd()`). Worth checking:

```bash
ls -la /etc/snowcrash/
cat /etc/snowcrash/hiro.conf
ls -la /var/log/snowcrash/
```

## Status

`f2av5il02puano7naaf6adaf3a` (26 chars) is the value in `.flag_data` and was
accepted as the `level01` password per the transcript. The `.flag` file content
was never independently read, and `hiro` cannot be made to read it (no exec).

Note: this also explains the earlier `/proc/813/cmdline` leak - the credential
was resident in `hiro`'s process memory, not hidden in `/proc` by design.

Correction: that `/proc/813/cmdline` string was read as
`/opt/snowcrash/level01/gargoylekooda7puivaav1idi4f57q8iq0` - i.e. the binary is
`gargoyle` and `kooda7puivaav1idi4f57q8iq0` was its argv. That argv value is the
**level01** credential (password for level02), not level00's.
