<!-- STATUS: NOT YET RECOVERED FROM THIS VM -->
> **Status: pending verification.** This document records the *planned*
> mechanism and the recon steps to confirm it on the running VM. The flag in
> `../flag` has **not** been read from this VM yet and must not be presented as
> verified during the evaluation. Levels 00-05 are verified; see
> `../../STATUS.md`.

# level09 - byte-indexed cipher

## Flag

`s19q3m3u4toaequegh8ahpicel`

## Method as stated in the recap

A binary encrypts with a position-dependent shift, `char[i] + i`. The algorithm
was inverted to decrypt the token, then `su flag09`.

## Verification status: UNVERIFIED

No terminal output, no source, no ciphertext sample in the transcript.

## The inversion, for the record

If encryption is `out[i] = (in[i] + i) mod 256`, then decryption is
`in[i] = (out[i] - i) mod 256`. Quick check script:

```python
s = open('ciphertext', 'rb').read()
print(bytes((b - i) % 256 for i, b in enumerate(s)))
```

If the shift is applied only to alphabetic characters, the modulo must be taken
over the 26-letter alphabet instead, not 256 - the two give different results.

## To do

```bash
ls -la /opt/snowcrash/level09/
file /opt/snowcrash/level09/*
strings -a /opt/snowcrash/level09/*
```

Record the ciphertext and the exact decryption used.
