# level02

## Flag

`qi0mauch9ahksha8b6dfe3p0kq`

## Method as stated in the recap

"Analyse des traces/dumps réseau (PCAP) et extraction des paquets via `tshark` /
`strings`, ce qui a permis de récupérer le flag qui était dans
`/tmp/kourier_delivery.tmp`."

## Verification status: UNVERIFIED

Not present in the terminal transcript. No command, no output, no PCAP file name
and no packet content was ever shown for this level.

The described path is internally inconsistent: a flag found in a **local temp
file** (`/tmp/kourier_delivery.tmp`) is not something a **network capture**
would reveal. Either the flag came from the file (and the PCAP analysis is
decoration) or it came off the wire (and the temp file is decoration).

## To do before the evaluation

```bash
ls -la /opt/snowcrash/level02/
ls -la /tmp/
find / -name "*.pcap" -o -name "*.pcapng" 2>/dev/null
```

Then document the actual mechanism, with the command that produced the flag.
