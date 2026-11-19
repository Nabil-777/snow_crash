# Snow Crash

42 security project - version 4.0. Introduction to cyber security through a
deliberately vulnerable VM.

## Premise

Each level `levelNN` has a home directory containing `.flag`, readable only by
the matching `flagNN` account. The flag you recover **is the SSH password for
the next level**. You never modify the `.ova`; you exploit the running server.

## Connection

```
ssh level00@<vm-ip> -p 4242
# password: level00
```

The VM is imported from the provided `.ova` into VirtualBox. NAT networking is
used, so identify the address from the host.

## Rules

- **Brute-forcing SSH is forbidden** and fails the evaluation immediately. Only
  the intended exploit path, and you must explain every step.
- **No binary files in the repository.** If you need a file from the VM,
  download it during the evaluation.
- Do not modify or clone the `.ova`.
- The mandatory part is `level00` through `level10` (11 levels, `level10` is the
  boss fight: a non-trivial binary protocol you must reconstruct before injecting).
- Bonus (`bonus01`-`bonus05`) is only assessed if the mandatory part is
  **PERFECT**, including `level10`. Each bonus level uses a technique that
  appears nowhere in the mandatory path.
- The first bonus password is **not** the last mandatory flag.
- Group project, human evaluation, submitted as a Git repository.

## Layout

```
levelNN/
  flag          recovered flag for this level
  resources/    scripts, notes and sources used to solve it
```

## Progress

See [STATUS.md](STATUS.md) for per-level state and verification status of each
recovered flag.
