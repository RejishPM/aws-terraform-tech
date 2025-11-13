## Purpose
Short, actionable guidance for AI coding assistants working on this repository (Terraform AWS webservers).

## Big picture
- This repo provisions a simple AWS network and two EC2 web servers (Linux + Windows) using Terraform.
- Key resources live in `main.tf`: VPC (`aws_vpc.main`), public subnet (`aws_subnet.public`), IGW, route table, two security groups (`aws_security_group.linux_sg`, `aws_security_group.windows_sg`) and two EC2 instances (`aws_instance.linux_web`, `aws_instance.windows_web`).
- AMI selection uses data sources: `data.aws_ami.amazon_linux` and `data.aws_ami.windows` to always pick recent AMIs.

## What to know before editing
- Provider constraint: `required_providers.aws` pinned to `~> 5.0` in `main.tf`. Maintain compatibility when adding AWS resources.
- Variables referenced but not all declared here: `var.aws_region`, `var.project_name`, `var.instance_type`, `var.windows_instance_type`. Check `variables.tf` and add missing variable definitions if required.
- `variables.tf` currently contains only `public_key_path` (default `~/.ssh/id_rsa.pub`). On Windows prefer absolute paths (e.g., `C:\Users\YOU\.ssh\id_rsa.pub`) or use an environment variable.
- `outputs.tf` is present but empty — there are no outputs defined. If you need instance public IPs add outputs for `aws_instance.linux_web.public_ip` and `aws_instance.windows_web.public_ip`.

## Common developer workflows (specific commands)
- Initialize: `terraform init` (run in repo root).
- Plan: `terraform plan -out=tfplan` (inspect plan before apply).
- Apply: `terraform apply tfplan` or `terraform apply -auto-approve` for automated runs.
- Credentials: Terraform uses the standard AWS provider chain (environment variables, shared credentials file). Ensure `AWS_ACCESS_KEY_ID`/`AWS_SECRET_ACCESS_KEY` or an authenticated AWS CLI profile is available.

## Patterns & conventions in this repo
- Tagging: resources use `Name = "${var.project_name}-<suffix>"` consistently. When creating new resources, follow this tag naming convention.
- Naming of core resources: keep the explicit resource names used in `main.tf` (e.g., `aws_instance.linux_web`, `aws_security_group.linux_sg`) so downstream references stay predictable.
- User data: bootstrapping is done inline via `user_data` heredocs for Linux (bash) and Windows (PowerShell). If modifying user data preserve the heredoc style and ensure proper escaping for embedded HTML.
- Security posture: ingress rules open SSH (22) and RDP (3389) to `0.0.0.0/0` in the current code — this is discoverable, intentional for demo purposes. When hardening, restrict CIDR blocks or gate these via a bastion host.

## Integration points & external side-effects
- `aws_key_pair.main` reads a local public key file via `file(var.public_key_path)`. Ensure the file exists on the machine running Terraform.
- AMI lookups use `owners = ["amazon"]` and name filters. These are region-dependent; when changing `aws_region` expect different AMI IDs.
- No use of remote backend is declared; check for `terraform backend` configuration before running in teams. By default state will be local (`terraform.tfstate`).

## Quick examples to add or reference
- Add an output for the Linux instance public IP (place in `outputs.tf`):
  - Reference: `aws_instance.linux_web.public_ip` and `aws_instance.windows_web.public_ip`.

## What to avoid / watch for (discoverable pitfalls)
- Do not assume `~` path expansion for `file()` works the same across shells on Windows—prefer explicit absolute paths in CI.
- When changing provider version, run `terraform init -upgrade` and test for breaking provider changes (AWS v5 introduces some resource attribute changes).
- Be careful editing security groups: the repository currently permits open HTTP/HTTPS and management ports; changes affect live connectivity immediately after `apply`.

## Files to inspect for common tasks
- `main.tf` — main infra, naming, user_data.
- `variables.tf` — variable declarations (currently minimal); add variables here if you expose new configs.
- `outputs.tf` — currently empty; useful place to expose instance IPs, instance IDs, VPC id.

## If you need to modify the repo
- Preserve existing resource names and tag patterns.
- Add variables in `variables.tf` and reference them in `main.tf`. Default values are preferred for quick local testing.

## Final notes
- This repo is intentionally minimal/demonstrative. Most changes are safe in a disposable environment. For production, add a remote state backend, tighten security group ingress, and add outputs and IAM controls.

If any of these details are unclear or you'd like me to add example outputs, CI snippets, or a hardened variant, tell me which part to expand.
