# level01 - `gargoyle`

## Target

```
/opt/snowcrash/level01/gargoyle
```

## What the transcript actually shows

The `/proc/813/cmdline` read was:

```
/opt/snowcrash/level01/gargoylekooda7puivaav1idi4f57q8iq0
```

That is **binary path + argv concatenated**, exactly how `cmdline` stores it
(argv strings are NUL-separated, and `cat` renders the NULs invisibly):

```
/opt/snowcrash/level01/gargoyle \0 kooda7puivaav1idi4f57q8iq0 \0
```

So `kooda7puivaav1idi4f57q8iq0` is an **argv value passed to gargoyle**,
found in another process's command line - a leak, not the intended read.

## Correction to an earlier note

This was previously misread in this repository as the level00 credential. It is
not: level00's value is `f2av5il02puano7naaf6adaf3a`. `kooda7puivaav1idi4f57q8iq0`
is the level01 -> level02 credential.

## Status

Accepted per the transcript recap as the level01 credential (password for
`level02`). The binary `gargoyle` itself was never analysed in the transcript,
so the intended path for this level is still **undocumented**.

## To do

```bash
ls -la /opt/snowcrash/level01/
file /opt/snowcrash/level01/gargoyle
strings -a /opt/snowcrash/level01/gargoyle
./gargoyle <arg>          # figure out what argv does
```

Document the intended mechanism before the evaluation - argv leakage through
`/proc` will not be accepted as the solution.
