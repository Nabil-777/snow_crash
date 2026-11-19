<!-- STATUS: NOT YET RECOVERED FROM THIS VM -->
> **Status: pending verification.** This document records the *planned*
> mechanism and the recon steps to confirm it on the running VM. The flag in
> `../flag` has **not** been read from this VM yet and must not be presented as
> verified during the evaluation. Levels 00-05 are verified; see
> `../../STATUS.md`.

# level06 - PHP `preg_replace` /e

## Flag

`wizelohxamaiuiia2uinaes4a`

## Method as stated in the recap

`/home/user/level06/level06.php` uses `preg_replace` with the `/e` modifier,
which evaluates the replacement string as PHP code, allowing execution as
`flag06`.

## Verification status: UNVERIFIED

No terminal output for this level appears in the transcript - no file listing,
no source dump, no exploit command, no result.

Note on the stated path: a repeated `preg_replace` exploitation pattern is a
classic of the *older* Snow Crash generation and matches level06 in many public
write-ups. That does not prove it applies to this VM, which has already been
shown to differ from the published version (level05 uses a WASM module here,
`openarenaserver` elsewhere).

## To do

```bash
ls -la /home/user/level06/ /opt/snowcrash/level06/ 2>/dev/null
cat /home/user/level06/level06.php
php -v
```

Confirm the `/e` modifier is actually present, then record the payload used and
the resulting output.
