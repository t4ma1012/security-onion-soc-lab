# Security Onion SOC Lab

Network security monitoring and intrusion detection lab built with Security Onion on VMware.
Course project for NT534 - Advanced Computer Network Security.

Seven attack scenarios are run inside an isolated network, then investigated from the SOC Console.

## Use cases

| ID | Scenario | Folder |
|----|----------|--------|
| UC01 | Port scan / reconnaissance | [scripts/UC01](scripts/UC01) |
| UC02 | FTP brute force | [scripts/UC02](scripts/UC02) |
| UC03 | FTP file access and transfer monitoring | [scripts/UC03](scripts/UC03) |
| UC04 | SQL injection (DVWA) | [scripts/UC04](scripts/UC04) |
| UC05 | Single-source DoS flood | [scripts/UC05](scripts/UC05) |
| UC06 | HTTP data exfiltration | [scripts/UC06](scripts/UC06) |
| UC07 | Malware delivery and C2 (simulated) | [scripts/UC07](scripts/UC07) |

## Layout

- `docs/design.md` - architecture, design and detailed analysis of each use case
- `docs/network.md` - VMware virtual network setup
- `scripts/` - machine setup scripts, runbook and per-use-case demo scripts

Documentation is written in Vietnamese.

## Disclaimer

For education only. Run these scripts only against machines you own, inside an isolated lab network.
