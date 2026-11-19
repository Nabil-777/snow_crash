<!-- STATUS: NOT YET RECOVERED FROM THIS VM -->
> **Status: pending verification.** This document records the *planned*
> mechanism and the recon steps to confirm it on the running VM. The flag in
> `../flag` has **not** been read from this VM yet and must not be presented as
> verified during the evaluation. Levels 00-05 are verified; see
> `../../STATUS.md`.

# level08 - symlink bypass of a filename filter

## Flag

`s5cAhoAfNT9GrgqykhZavyBg9`

## Method as stated in the recap

A SUID binary reads a file but refuses any path containing "token". The check
was bypassed with a symbolic link in `/tmp` pointing at flag08's token file.

## Verification status: UNVERIFIED

No terminal output in the transcript for this level.

## Sanity check on the flag itself

This one stands out from every other mandatory flag:

- it is 25 characters - but so are `level04`, `level05`, `level06`, `level07`
  and `level10`, so length alone proves nothing
- it is the **only** flag containing uppercase letters (`A`, `N`, `T`, `G`, `Z`,
  `B`); every other mandatory flag is lowercase alphanumeric
- it is the only flag whose character set mixes case in that way, which is more
  typical of a Base64-ish encoded value than a Snow Crash token

Not proof of an error - a flag can be any string - but re-read it from
`/home/flag08/.flag` before submitting.

## To do

```bash
ls -la /opt/snowcrash/level08/
file /opt/snowcrash/level08/*
strings -a /opt/snowcrash/level08/* | grep -i token
ln -s /home/flag08/token /tmp/safe
./<binary> /tmp/safe
```
