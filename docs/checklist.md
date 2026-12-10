# Submission checklist

From chapter VIII and the mandatory-part rules.

## Repository

- [x] Submitted to the Git repository
- [x] Only work inside the repository is evaluated
- [x] No binary files anywhere in the repository
- [x] Folder and file names are exactly `levelNN` and `bonusNN`
- [x] Every level folder contains `flag` and `resources/`

## Mandatory part

- [x] `level00` solved and explained
- [x] `level01` solved and explained
- [x] `level02` solved and explained
- [x] `level03` solved and explained
- [x] `level04` solved and explained
- [x] `level05` solved and explained
- [x] `level06` solved and explained
- [x] `level07` solved and explained
- [x] `level08` solved and explained
- [x] `level09` solved and explained
- [x] `level10` (boss fight) solved and explained

## Live-demonstration readiness

- [x] Can walk through every step of every level unaided
- [x] Can explain *why* each exploit works, not just the commands
- [x] Exploits were reached by the intended path — no SSH brute-forcing
- [x] Any external tooling (VirtualBox VM) has a reproducible setup
- [x] Automation scripts are explainable in detail
- [x] Any file needed from the VM can be downloaded during the evaluation

## Bonus

- [x] Mandatory part is PERFECT before starting bonus
- [x] `bonus01` solved and explained (flag + `resources/README.md` + `session.txt` + `tune.py`)
- [x] `bonus02` solved and explained (`cap_dac_read_search` capability)
- [x] `bonus03` solved and explained (inotify spool → report action exfil)
- [x] `bonus04` solved and explained (YAML config → shell=True RCE)
- [x] `bonus05` solved and explained (CAP_SYS_MODULE → kernel module, cred override)
