# Per-Developer Terraform Workflow

This project lets each developer deploy their own isolated stack on a shared AWS
account (e.g. `app-developer1`, `app-developer2`) without colliding with anyone else.

## How it works

Isolation comes from two mechanisms working together:

- **Per-developer resource names** — every named AWS resource is prefixed with
  `app-<workspace>`, driven by the Terraform workspace name. This keeps
  globally-unique names (Lambda functions, IAM roles) from colliding.
- **Per-developer state** — each Terraform workspace has its own state file, so
  developers don't overwrite each other's resource tracking.

The workspace name *is* the developer identity. In `main.tf`:

```hcl
locals {
  prefix = "app-${terraform.workspace}"
}
```

So workspace `developer1` produces `app-developer1-helloWorldFunction`,
`app-developer1-hello-world-lambda-role`, and so on.

## Commands

### One-time setup (first time in the repo)

```bash
terraform init
```

Downloads the AWS and archive providers into `.terraform/`. Run once per
machine/clone; re-run only if provider versions change.

### Create your personal workspace (first time only)

```bash
terraform workspace new <yourname>
```

Replace `<yourname>` with your own identifier. This creates the workspace *and*
switches you into it. Done once — the workspace will persist.

### Start of every session — select your workspace

```bash
terraform workspace select <yourname>
terraform workspace show          # confirm you're in the right one
```

`init` and `workspace new` are one-time; `workspace select` guarantees each session operates on *your* stack, not the default.

### The normal work loop

```bash
terraform plan      # preview changes to YOUR stack
terraform apply     # create/update — type "yes"
```

After apply, check the `developer_stack` output to confirm which stack you're on.

### Tear down at end of session

```bash
terraform destroy   # removes only YOUR stack's resources
```

`destroy` only touches resources in the currently-selected workspace's state, so
each developer cleans up independently. Running this after each session is the
primary cost-control guard on a real AWS account.

## Mental model

| When | Command | Frequency |
|------|---------|-----------|
| First time in repo | `terraform init` | Once per clone |
| Create your stack identity | `terraform workspace new <name>` | Once per developer |
| Start of each session | `terraform workspace select <name>` | Every session |
| Preview / deploy | `terraform plan` / `terraform apply` | As needed |
| Clean up | `terraform destroy` | End of each session |

**Most common mistake:** forgetting `terraform workspace select` and accidentally
applying to the `default` workspace. When in doubt, run `terraform workspace show`
first and glance at the `developer_stack` output after apply.

## Note on state

With local workspaces, each developer's state lives only on their own machine
under `terraform.tfstate.d/`. 
