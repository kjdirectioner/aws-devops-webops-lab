# Engineering Troubleshooting and Lessons Learned

Notes on real issues I ran into while building and updating `aws-devops-webops-lab` and how I fixed them.

---

## 1. Legacy public-SSH setup: locked out after enabling UFW without an allow rule

**What happened**  
During the initial, public-IP EC2 setup, I enabled UFW without first adding an allow rule for SSH port 22. My current session stayed alive until it expired, and after that I was locked out of the instance over SSH. This was part of the earlier access design; the current private-subnet design uses EICE and does not open SSH to the public internet.

**How I fixed it**
1. Used **AWS Systems Manager → Session Manager** in the AWS Console to reach the instance without SSH. This recovery path depends on SSM being configured for the instance.
2. Allowed SSH traffic through the firewall and verified the rule:
   ```bash
   sudo ufw allow 22/tcp
   sudo ufw status
   ```
3. Reconnected over SSH normally to confirm access was restored.

**Takeaway**  
Before enabling a host firewall, verify the intended administrative access path and add only the required allow rules. For the current private-subnet design, use the EICE path rather than opening SSH broadly. Keep Session Manager configured as a recovery option where the environment supports it.

---

## 2. Adding remote state locking (DynamoDB → S3 native locking)

**What happened**  
As the lab grew and I started running Terraform from both my Mac mini and GitHub Actions, I realized I needed remote state locking to prevent overlapping Terraform runs from making concurrent changes to the same infrastructure and state.

**How I handled it**
1. Initially configured an **S3 remote backend with a legacy DynamoDB lock table** (`terraform-state-locks`) to guarantee only one `plan`/`apply`/`destroy` could run at a time.
2. Upgraded later to **S3 native state locking** (`use_lockfile = true`, supported in Terraform 1.10+; running `1.14.5`) inside `terraform-modular/providers.tf` and ran `terraform init --reconfigure` locally.
3. Verified locking actually worked by running `terraform plan` simultaneously in two terminals. The second terminal was blocked by S3 with `StatusCode: 412 (PreconditionFailed)` on the `.tflock` object.
4. Once `Deploy Lab #4` passed on GitHub Actions, deleted the unused `terraform-state-locks` DynamoDB table.

**Takeaway**  
When Terraform can run from multiple places, state locking prevents overlapping operations against the same state. S3-native locking provides that coordination without a separate DynamoDB table to manage.

---

## 3. CI failed on `terraform fmt -check` after migrating `providers.tf`

**What happened**  
After switching `providers.tf` from `dynamodb_table` to `use_lockfile = true`, GitHub Actions CI failed during `terraform fmt -check -recursive` on `providers.tf` (exit code 3), skipping the rest of the Terraform job.

**Why it happened**  
I edited `terraform-modular/providers.tf` manually and didn't fix the spacing alignment before pushing—nor did I run `terraform fmt -check` locally first. I also updated the matching docs (`docs/6-terraform-modular.md`) to reflect the new backend, while the unformatted line in `providers.tf` kept failing CI.

**What I did to fix it**
1. Ran `terraform fmt -recursive` from the repo root to fix the spacing in `terraform-modular/providers.tf`, then verified locally:
   ```bash
   terraform fmt -recursive
   terraform fmt -check -recursive
   ```
2. Committed the formatting correction and confirmed the Terraform CI job passed.

**Takeaway**  
Run `terraform fmt -check -recursive` locally before committing `.tf` changes, then confirm the Terraform CI job passes.
