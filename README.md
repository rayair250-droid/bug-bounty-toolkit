# bug-bounty-toolkit

A personal, reproducible setup for bug-bounty recon and defensive (blue-team / secure-coding) work on Linux.

This repo is **not a tool dump** — the third-party tools are not vendored here. It holds:

- **[`BUG_BOUNTY_REPOS.md`](BUG_BOUNTY_REPOS.md)** — a curated install list of the offensive tooling (recon, web, cloud, mobile, OSINT) with the exact commands to run each.
- **[`BLUETEAM_SECURE_CODING.md`](BLUETEAM_SECURE_CODING.md)** — the defensive counterpart: SAST / supply-chain scanners, secure-coding references (OWASP), and DFIR/detection tooling.
- **[`scripts/`](scripts)** — small helper scripts:
  - `recon-scope.sh` — scoped recon runner.
  - `fetch-policy.sh` — pull a program's policy/scope.
  - `bb-monitor.sh` — lightweight monitoring helper.
  - `safe-run.sh` — guarded execution wrapper.
  - `HUNTING.md` — a short hunting playbook.
  - `scopes/_TEMPLATE.txt` — template for a program scope file.

## Design

Everything is whitelist-gitignored: **only my own docs and scripts are versioned.** Cloned tools, binaries, virtualenvs, wordlists, recon output, and real program scopes/targets/findings are **never committed** — they stay local. So this repo is safe to make public without leaking any hunt data.

## Use only on authorized targets

These tools are for authorized security testing only: your own systems, or programs whose scope and rules explicitly permit it. Respect each program's rules (rate limits, no DoS, no out-of-scope hosts). You are responsible for how you use them.

## License

MIT — see [LICENSE](LICENSE).
