<!-- STATUS: NOT YET RECOVERED FROM THIS VM -->
> **Status: pending verification.** This document records the *planned*
> mechanism and the recon steps to confirm it on the running VM. The flag in
> `../flag` has **not** been read from this VM yet and must not be presented as
> verified during the evaluation. Levels 00-05 are verified; see
> `../../STATUS.md`.

# level10 - boss fight

## Flag

`g457ws0du8osi4t4tlea00cxe`

## Method as stated in the recap

TOCTOU race condition between `access()` and `open()`, exploited by rapidly
flipping a symlink in `/tmp` between a readable file and `/home/flag10/token`,
with a netcat listener.

## Verification status: UNVERIFIED - and this level matters most

No terminal output in the transcript for level10.

Two problems:

1. **The subject describes level10 differently.** It says this level "chains
   two technologies together to reach the flag" and "requires you to understand,
   reconstruct, and manipulate a **non-trivial binary protocol** before you can
   inject anything". A lone TOCTOU race on `access()`/`open()` is neither a
   binary protocol nor a two-stage chain. The subject's own description does not
   match the recap.

2. **TOCTOU is a well-known level10 pattern from other versions of this
   challenge.** Like the level05 `openarenaserver` answer, it plausibly comes
   from a published write-up rather than from this VM.

Since `level10` is assessed like any other mandatory level and is the gate for
the entire bonus part, an unverified answer here is the single biggest risk in
the submission.

## To do first - establish what level10 actually is

```bash
ls -la /opt/snowcrash/level10/
file /opt/snowcrash/level10/*
strings -a /opt/snowcrash/level10/* | head -50
./<binary> --help 2>&1
ss -tlnp 2>/dev/null
```

Look specifically for a listening service and a wire format - the subject's
"binary protocol" wording is the strongest signal available about the intended
path.

## Challenge for the write-up

Before the evaluation, be able to answer: what was the protocol, how was it
reconstructed (packet capture? `objdump`? fuzzing?), and at which byte offset
was the injection made. Two chained technologies must both be named.
