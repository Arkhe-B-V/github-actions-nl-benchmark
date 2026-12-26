# Arkhe Runners — Open Benchmark & Isolation Verification (`nl-2x` / `nl-4x`)

[![Runner Benchmark](https://github.com/Arkhe-B-V/github-actions-nl-benchmark/actions/workflows/benchmark.yml/badge.svg)](https://github.com/Arkhe-B-V/github-actions-nl-benchmark/actions/workflows/benchmark.yml)

Public verification and benchmark suite for **[Arkhe Runners](https://arkhe.nl/en/)** — managed, single-job isolated GitHub Actions runners hosted in the **Netherlands (`europe-west4`, Eemshaven)** and operated by **Arkhe B.V.** (Amsterdam, KvK `51507188`, EU VAT `NL850061623B01`).

> **Nederlands:** Openbare benchmark- en isolatiecontroles voor [Arkhe Runners](https://arkhe.nl/) — Nederlandse GitHub Actions-runners vanaf **€ 0,002/min**, 3× goedkoper dan GitHub, zonder maandabonnement en met Nederlandse btw-factuur.

---

## Why Teams Switch

| Dimension | GitHub-hosted | US runner startups | **Arkhe Runners (NL)** |
|---|---|---|---|
| **2 vCPU / 8 GB (`nl-2x`)** | `$0.006 / min` | `$0.004 / min` | **`€0.002 / min`** |
| **4 vCPU / 16 GB (`nl-4x`)** | `$0.012 / min` | `$0.008 / min` | **`€0.004 / min`** |
| **8 vCPU / 32 GB (`nl-8x`)** | `$0.022 / min` | `$0.016 / min` | **`€0.008 / min`** |
| **Monthly base / seat fee** | Plan / Enterprise | `$20–$100 / mo` | **`€0` (pay-as-you-go EUR)** |
| **Runner boot & cleanup billing** | Included | Varies | **`€0` (only `started_at → completed_at`)** |
| **Location & jurisdiction** | Variable | US Corp (CLOUD Act) | **Netherlands (EU · GDPR / NIS2)** |

### Production Track Record (`europe-west4`)
- **1,400+ completed production jobs** (`12,000+` active build minutes)
- **Zero-trust per-job VM isolation:** fresh Ubuntu 24.04 LTS VM per `workflow_job` via single-use GitHub JIT token
- **Zero cloud IAM credentials** attached to runner VMs (`serviceAccounts: []`) and **no public IPv4** per runner VM (outbound via Cloud NAT)
- **0 seconds post-job retention:** VM and boot disk are permanently deleted upon job completion
- **20s burst-aware Spot → Standard promotion:** short jobs co-scheduled with long suites automatically promote to non-preemptible Standard VMs (`0` burst-induced Spot preemptions)

---

## 1-Line Drop-In Migration

```diff
 jobs:
   test-and-build:
-    runs-on: ubuntu-latest
+    runs-on: nl-4x
```

Or paste the prompt from [`arkhe.nl/llms.txt`](https://arkhe.nl/llms.txt) directly into **Claude Code**, **Cursor**, or **GitHub Copilot**.

## What This Repository Runs

1. [`scripts/verify-isolation.sh`](scripts/verify-isolation.sh) — inspects OS, vCPU, RAM, pre-installed toolchains (Docker, Compose, Buildx, .NET 10, Node 22, Python 3.12), fresh boot uptime, and verifies **zero cloud IAM service accounts** on the metadata server.
2. [`scripts/benchmark.sh`](scripts/benchmark.sh) — runs a multi-core CPU/SHA256 + disk archive + Docker build smoke test and reports wall-clock time alongside per-minute rates.
3. [`.github/workflows/benchmark.yml`](.github/workflows/benchmark.yml) — runs the baseline on `ubuntu-latest` and (when `ARKHE_APP_INSTALLED=true` repository variable is enabled) compares directly against `nl-2x` and `nl-4x`.

## Links

- **Homepage (EN / NL):** [arkhe.nl/en/](https://arkhe.nl/en/) · [arkhe.nl/](https://arkhe.nl/)
- **Interactive Pricing Calculator:** [arkhe.nl/en/github-actions-pricing-calculator/](https://arkhe.nl/en/github-actions-pricing-calculator/)
- **GDPR & NIS2 Architecture:** [arkhe.nl/en/gdpr-nis2-eu-github-actions-runners/](https://arkhe.nl/en/gdpr-nis2-eu-github-actions-runners/)
- **Claude Code & Cursor CI Guide:** [arkhe.nl/en/claude-code-cursor-github-actions/](https://arkhe.nl/en/claude-code-cursor-github-actions/)
- **1,000 Free Minutes Console:** [arkhe.nl/en/app](https://arkhe.nl/en/app)
