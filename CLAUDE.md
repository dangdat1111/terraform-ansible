# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repository is

A **learning workspace** for mastering Terraform and Ansible — not a product. The owner is studying both tools from first principles through to advanced, production-grade usage, with the explicit goal of applying them to **real production projects**. The bar is "how large companies actually run Terraform/Ansible," not toy examples.

The repo is **scaffolded** (see `README.md` for the full curriculum map): numbered topic dirs under `terraform/` (01→08) and `ansible/` (01→07), a `capstone/` combining both, cross-cutting theory in `docs/`, env setup in `00-setup/`, and helper scripts in `scripts/`. `terraform/01-basics/` is the **fully-built reference lesson** (runs locally via `random`/`local` providers); every other lesson is a stub README to fill in incrementally, following `docs/_TEMPLATE.md` (Mục tiêu → Bản chất → Lab → Production note → Challenge → Pitfalls).

## Working mode (read this first)

- **The user is learning.** Default to teaching: explain the *why* and the underlying mechanics (state, dependency graph, idempotency, providers, modules vs roles), not just commands that work. Connect each concept to how it's used in production at scale.
- **Respond in Vietnamese** unless asked otherwise — the user communicates in Vietnamese. Keep code, identifiers, and command snippets in English.
- **Prefer production patterns over shortcuts.** When showing a technique, also note the production-grade version (remote state + locking, workspaces/environments, module versioning, secrets handling, CI gates, drift detection) and the trade-offs companies weigh.
- When introducing a new topic, a small **runnable example** the user can `plan`/`apply` (or `ansible-playbook --check`) locally beats prose.

## Tooling state on this machine

Verified at init — re-check before relying on these:

| Tool | Status | Notes |
|------|--------|-------|
| `terraform` | **v1.15.5 installed** | Primary IaC tool here |
| `docker` | **installed (v29.x)** | Best local target/provider for hands-on labs without cloud cost |
| `python3` | **3.9.6 installed** | Ansible's runtime |
| `ansible` / `ansible-playbook` | **NOT installed** | `pip3 install ansible` (or `pipx install ansible`) before any Ansible lab |
| `ansible-lint` | NOT installed | `pip3 install ansible-lint` |
| `tflint` | NOT installed | Suggest `brew install tflint` when starting linting |
| `terraform-docs` | NOT installed | `brew install terraform-docs` for module docs |
| `tofu` (OpenTofu) | NOT installed | Mention as the open-source Terraform fork when relevant |
| `aws` CLI | NOT installed | No cloud credentials assumed — prefer Docker/local providers for examples unless the user sets up a cloud account |

**Default to free, local labs** (Docker provider, `null_resource`/`local-exec`, localhost Ansible) so the user can run everything without provisioning paid cloud resources. Only reach for AWS/GCP/Azure when the user explicitly wants cloud practice and has set up credentials.

## Common commands

### Terraform (run inside the directory containing the `.tf` files)
```bash
terraform init                 # download providers/modules, set up backend
terraform fmt -recursive       # canonical formatting
terraform validate             # static/config validation (after init)
terraform plan                 # preview changes; add -out=plan.tfplan to apply exactly
terraform apply                # apply (asks for confirmation)
terraform apply plan.tfplan    # apply a saved plan, no re-prompt
terraform destroy              # tear down — always confirm intent first
terraform console              # REPL for expressions/functions
terraform state list           # inspect resources tracked in state
terraform show                 # human-readable current state/plan
```

### Ansible (after installing — see tooling table)
```bash
ansible-playbook -i inventory site.yml --check     # dry run (no changes)
ansible-playbook -i inventory site.yml --diff      # show what would change
ansible-playbook -i inventory site.yml --tags web  # run a subset
ansible -i inventory all -m ping                   # connectivity check
ansible-lint playbook.yml                           # lint
ansible-galaxy role init <role>                     # scaffold a role
ansible-vault encrypt secrets.yml                   # encrypt sensitive vars
```

## Repo conventions as it grows

- Git is initialized (branch `main`); `.gitignore` already excludes `*.tfstate*`, `.terraform/`, `*.tfvars`, vault password files, keys, etc. — **but tracks `.terraform.lock.hcl`** on purpose (production pins provider versions). `scripts/validate-all.sh` (fmt+validate every TF dir) and `scripts/check-tools.sh` (tool status) are the quick gates.
- Keep each lesson/topic self-contained in its own directory (e.g. `01-terraform-basics/`, `modules/<name>/`, `ansible/roles/<name>/`) so examples stay independently runnable.
- **Never commit state files, `.tfvars` containing secrets, or unencrypted Ansible secrets.** Use Ansible Vault for the latter; for Terraform, model remote state (S3+DynamoDB, GCS, Terraform Cloud) as the production pattern even when labs use local state.

## Safety

- `terraform apply`/`destroy` and `ansible-playbook` (without `--check`) change real systems. For anything pointing at non-local infrastructure, **confirm scope with the user and prefer `plan` / `--check --diff` first.**
- Treat the working directory's state files as the source of truth — don't hand-edit `*.tfstate`; use `terraform state` subcommands.
