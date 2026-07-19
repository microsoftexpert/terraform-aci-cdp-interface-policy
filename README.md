# 💙 Cisco ACI **CDP Interface Policy** Terraform Module

> Manage a Cisco ACI **CDP interface policy** — a fabric access policy (class `cdpIfPol`, DN `uni/infra/cdpIfP-{name}`) that controls Cisco Discovery Protocol on the fabric ports it is assigned to — as a typed, secure-by-default building block targeting `CiscoDevNet/aci ~> 2.20`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.3.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/CiscoDevNet%2Faci-~%3E%202.20-00BCEB?logo=cisco&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages a single ACI CDP interface policy and its metadata tail as one coherent, secure-by-default unit:

- 📡 **The CDP interface policy** (`aci_cdp_interface_policy.this`) — a fabric access (infrastructure) policy in the ACI Management Information Tree (MIT), addressed by the Distinguished Name `uni/infra/cdpIfP-{name}`.
- 🔌 **The CDP administrative state** — `admin_state` (`enabled` / `disabled`) controls whether Cisco Discovery Protocol runs on ports assigned this policy.
- 🏷️ **The ACI metadata tail** — `annotation` (preserved as `orchestrator:terraform` so Terraform-managed objects are identifiable in APIC), `name_alias`, and `description`, plus `owner_key` / `owner_tag` and the `annotations` / `tags` key-value lists.
- 🔑 **No parent DN, no credentials** — the policy is a fabric-infrastructure object created directly under `uni/infra`; authentication and the APIC URL are the caller's provider concern and are never module variables.

> 💡 **Why it matters:** CDP interface policies are a small building block of the access-policy model, but they are referenced by name from every interface/port policy group that needs CDP behavior control — getting the policy's identity, defaults, and metadata right once means every policy group that consumes it inherits a consistent, auditable posture.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  apic["Cisco APIC fabric (provider auth, out of band)"]:::ext
  cdp["terraform-aci-cdp-interface-policy (this module)"]:::this
  cls["aci_cdp_interface_policy - class cdpIfPol - DN uni/infra/cdpIfP-{name}"]:::keystone
  lapg["terraform-aci-leaf-access-port-policy-group"]:::sib
  labpg["terraform-aci-leaf-access-bundle-policy-group"]:::sib
  sapg["terraform-aci-spine-access-port-policy-group"]:::sib
  lldp["terraform-aci-lldp-interface-policy"]:::sib
  mcp["terraform-aci-mcp-interface-policy"]:::sib

  apic -->|"provider configured by caller"| cdp
  cdp -->|"manages"| cls
  cdp -->|"cdp_interface_policy_name (by name)"| lapg
  cdp -->|"cdp_interface_policy_name (by name)"| labpg
  cdp -->|"cdp_interface_policy_name (by name)"| sapg
  lldp -.->|"sibling access policy"| cdp
  mcp -.->|"sibling access policy"| cdp

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef keystone fill:#0D274D,color:#fff,stroke:#0D274D;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

The CDP interface policy is a leaf object in the fabric access-policy tree — it takes no parent DN and emits an `id` (its DN, `uni/infra/cdpIfP-{name}`) and `name` that leaf/spine interface and port-channel policy groups consume when they wire a CDP relation.

## 🧬 What this module builds

```mermaid
graph TD
  n["cdp_interface_policy.name (required, immutable)"]:::in
  as["admin_state (enabled/disabled)"]:::in
  meta["annotation / name_alias / description / owner_key / owner_tag"]:::in
  at["annotations / tags (key/value maps)"]:::in
  this["aci_cdp_interface_policy.this (keystone, cdpIfPol)"]:::this
  oid["output: id (DN uni/infra/cdpIfP-{name})"]:::out
  onm["output: name"]:::out

  n --> this
  as --> this
  meta --> this
  at --> this
  this --> oid
  this --> onm

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `aci_cdp_interface_policy` | `this` | 1 (keystone) | The CDP interface policy (`cdpIfPol`). |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.3.0` (uses `optional()` object defaults) |
| Provider | `CiscoDevNet/aci ~> 2.20` |
| Provider block | **None in this module** — the caller configures and authenticates the provider (username/password, X.509 signature, or login domain) out of band. |
| Scope | None — the policy is a fabric-infrastructure object created directly under `uni/infra` (no parent DN). |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **`cdp_interface_policy.name` is immutable.** Changing it forces replacement — a new policy DN, and any interface/port policy group still referencing the old name by relation is affected on the next apply.
- ⚠️ **`admin_st` is deprecated in favor of `admin_state`.** The live schema still exposes both, but setting `admin_st` alongside `admin_state` errors with "Invalid Attribute Combination", and `admin_st` alone raises a deprecation warning. This module exposes only `admin_state`.
- ℹ️ **`admin_state` is a closed enum**, confirmed against the live provider's validator error: `"enabled"` or `"disabled"`. The provider default is `"enabled"`.
- ℹ️ **`aci_cdp_interface_policy` is a migrated (plugin-framework) resource** in this provider line. `annotations` and `tags` are typed `{ key, value }` lists — assigned with `=`, not as HCL `block {}` stanzas.
- ⚠️ **`annotation` (singular) and `annotations` (plural) are different fields.** `annotation` is the single orchestrator marker (defaults to `orchestrator:terraform`); `annotations` is the separate user-defined tagAnnotation list. This module manages both.
- ℹ️ **`id` is the DN** (`uni/infra/cdpIfP-{name}`), computed by APIC at create. It is the value downstream policy-group modules consume by name or DN.
- ℹ️ **No parent DN variable.** Unlike tenant-scoped objects, this resource has no `parent_dn`/`tenant_dn` argument at all — it always lands at `uni/infra/cdpIfP-{name}`, one fixed level under the fabric access-policy root.

## 🔑 Required APIC Roles & Privileges

Scope the caller's APIC login to the least privilege this module needs:

- **Create / delete a CDP interface policy:** the `admin` role, or a custom role with **write** privilege on the fabric-connectivity (or broader `infra`) policy domain — CDP interface policies live in the fabric access-policy tree, not inside a tenant's security domain.
- **Day-2 management:** can be delegated to a custom role **write**-scoped to fabric access-policy objects (the `infraInfra` subtree).
- **Referencing interface/port policy groups:** need **read** on this policy to bind it by name.

The module never sees a credential — authentication is a provider/caller concern supplied out of band (e.g. `ACI_USERNAME` / `ACI_PASSWORD`, or `ACI_PRIVATE_KEY` / `ACI_CERT_NAME` for signature-based auth).

## Cisco ACI Prerequisites

- A reachable Cisco APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, with the provider configured and authenticated by the caller.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- No parent object is required to exist first — the policy is created directly under the fabric-wide `uni/infra` container.
- A custom role scoped to fabric access-policy objects if you are delegating day-2 management away from `admin`.

## 📁 Module Structure

```
terraform-aci-cdp-interface-policy/
├── providers.tf     # terraform{} + required_providers (aci ~> 2.20); no provider block
├── variables.tf     # the cdp_interface_policy object — deeply typed, secure defaults, heredoc schema, validations
├── main.tf          # aci_cdp_interface_policy.this (keystone) + metadata tail
├── outputs.tf       # id (the DN) first, then name
├── README.md        # this document
├── SCOPE.md         # cross-module contract (scope, consumes/emits, roles, prerequisites)
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
# The caller configures the provider (authentication is out of band).
provider "aci" {
  # username / password, or private_key + cert_name for signature auth;
  # url = "https://apic.example.com"; set insecure = false in production.
}

module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"

  cdp_interface_policy = {
    name = "cdp-enabled"
  }
}

output "cdp_interface_policy_dn" {
  value = module.cdp_interface_policy.id # pass this (or .name) to policy-group modules
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `cdp_interface_policy` | `object({...})` | caller (policy name + admin state + metadata tail) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | CDP interface policy DN (`uni/infra/cdpIfP-{name}`) — primary reference | leaf-access-port-policy-group, leaf-access-bundle-policy-group, spine-access-port-policy-group — any module that wires a CDP relation |
| `name` | Policy name | policy-group modules that relate by name; composition / audit |

## 📚 Example Library

<details><summary><strong>1 · Minimal — CDP enabled with secure defaults</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"

  cdp_interface_policy = {
    name = "cdp-enabled"
  }
}
```

> 💡 The minimal call creates the policy with `admin_state` left at the provider's `enabled` default. `annotation` is preserved as `orchestrator:terraform`, so the object is identifiable as Terraform-managed in APIC.
</details>

<details><summary><strong>2 · CDP explicitly disabled</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"

  cdp_interface_policy = {
    name        = "cdp-disabled"
    admin_state = "disabled"
    description = "CDP disabled for security-sensitive edge ports"
  }
}
```

> 🔒 Disabling CDP on ports facing untrusted or third-party equipment reduces the discovery-protocol attack surface — a common posture for demarcation and colocation ports.
</details>

<details><summary><strong>3 · Description and GUI alias</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"

  cdp_interface_policy = {
    name        = "cdp-enabled"
    name_alias  = "CDP-Enabled"
    description = "Standard CDP-enabled policy for internal fabric-facing ports"
  }
}
```

> ℹ️ `name_alias` is a display alias shown in the APIC GUI; `name` remains the immutable identity encoded in the DN.
</details>

<details><summary><strong>4 · A custom annotation marker</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"

  cdp_interface_policy = {
    name       = "cdp-enabled"
    annotation = "orchestrator:terraform:network-platform"
  }
}
```

> 🔒 Keep the `orchestrator:terraform` prefix so Terraform-managed objects stay identifiable in APIC. This suite defaults `annotation` to `orchestrator:terraform`; override it only to extend, not to erase, that marker.
</details>

<details><summary><strong>5 · User metadata via the annotations (tagAnnotation) list</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"

  cdp_interface_policy = {
    name = "cdp-enabled"
    annotations = {
      "cost-center" = "CC-4021"
      "environment" = "production"
      "owner"       = "network-platform"
    }
  }
}
```

> ℹ️ `annotations` is given as an ergonomic `{ key = value }` map and rendered as the ACI `tagAnnotation` `{key, value}` list. Keys are unique by construction.
</details>

<details><summary><strong>6 · Classification tags (tagTag) list</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"

  cdp_interface_policy = {
    name = "cdp-enabled"
    tags = {
      "tier" = "access"
      "site" = "dc1"
    }
  }
}
```

> ℹ️ `tags` maps to the ACI `tagTag` list — use it for classification/labeling distinct from the free-form `annotations`.
</details>

<details><summary><strong>7 · Ownership and correlation keys</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"

  cdp_interface_policy = {
    name      = "cdp-enabled"
    owner_key = "cmdb-9137"
    owner_tag = "provisioned-by-network-automation"
  }
}
```

> ℹ️ `owner_key` and `owner_tag` let external systems correlate this object with their own records — neither carries security posture.
</details>

<details><summary><strong>8 · A fully-annotated policy (all metadata)</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"

  cdp_interface_policy = {
    name        = "cdp-enabled"
    admin_state = "enabled"
    name_alias  = "CDP-Enabled"
    description = "Standard CDP-enabled policy"
    owner_key   = "cmdb-9137"
    owner_tag   = "network-automation"
    annotations = { "cost-center" = "CC-4021", "environment" = "production" }
    tags        = { "tier" = "access" }
  }
}
```

</details>

<details><summary><strong>9 · Least-privilege operating model (documentation variant)</strong></summary>

```hcl
# Configure the provider with a login scoped to fabric access-policy management —
# not a fabric-wide admin — for day-2 changes to an existing policy.
provider "aci" {
  # username    = "svc-fabric-access-admin"  # a custom role, write-scoped to
  #                                           # the infraInfra subtree
  # private_key = var.apic_private_key        # signature auth avoids login-rate limits
  # cert_name   = "terraform-cert"
  # url         = "https://apic.example.com"
  # insecure    = false
}

module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"
  cdp_interface_policy = { name = "cdp-enabled" }
}
```

> 🔒 Creating fabric access policies does not require full fabric-wide `admin` — scope the login to a custom role with write on the `infraInfra` subtree. Prefer signature-based (X.509) auth for automation to avoid APIC login-rate thresholds.
</details>

<details><summary><strong>10 · Many CDP policies from one definition (caller-side for_each)</strong></summary>

```hcl
locals {
  cdp_policies = {
    "cdp-enabled"  = { name = "cdp-enabled", admin_state = "enabled" }
    "cdp-disabled" = { name = "cdp-disabled", admin_state = "disabled" }
  }
}

module "cdp_interface_policies" {
  source   = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"
  for_each = local.cdp_policies

  cdp_interface_policy = each.value
}

output "cdp_interface_policy_dns" {
  value = { for k, m in module.cdp_interface_policies : k => m.id }
}
```

> 💡 Instantiate the module with `for_each` to manage a small set of CDP posture variants (enabled/disabled) from a single, auditable map.
</details>

<details><summary><strong>11 · Reading outputs for downstream wiring</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"
  cdp_interface_policy = { name = "cdp-enabled" }
}

output "cdp_interface_policy_dn"   { value = module.cdp_interface_policy.id }   # uni/infra/cdpIfP-cdp-enabled
output "cdp_interface_policy_name" { value = module.cdp_interface_policy.name }
```

</details>

<details><summary><strong>12 · Wiring the CDP policy name into a leaf access port policy group</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"
  cdp_interface_policy = { name = "cdp-enabled" }
}

module "leaf_access_port_pg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-access-port-policy-group.git?ref=v1.0.0"

  leaf_access_port_policy_group = {
    name = "server-facing-pg"
    relation_to_cdp_interface_policy = {
      cdp_interface_policy_name = module.cdp_interface_policy.name
    }
  }
}
```

> ℹ️ Interface/port policy groups reference this policy by `name`, not by full DN — the relation resolves through the ACI relation object (`cdpIfPol` target).
</details>

<details><summary><strong>13 · Disabled-CDP policy for demarcation ports</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"

  cdp_interface_policy = {
    name        = "cdp-demarc-disabled"
    admin_state = "disabled"
    description = "CDP disabled on demarcation/colocation-facing ports"
  }
}
```

> 🔒 A dedicated disabled-CDP policy for external-facing or third-party demarcation ports keeps the discovery-protocol posture explicit and auditable, separate from the internal fabric default.
</details>

<details><summary><strong>14 · Paired with a sibling interface policy (LLDP) for a shared posture</strong></summary>

```hcl
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"
  cdp_interface_policy = { name = "discovery-disabled", admin_state = "disabled" }
}

module "lldp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-lldp-interface-policy.git?ref=v1.0.0"
  # lldp_interface_policy = { name = "discovery-disabled", ... }
}
```

> 💡 CDP and LLDP interface policies are siblings in the fabric access-policy tree — pair them under matching names when a policy group needs a consistent discovery-protocol posture across both protocols.
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — CDP policy → leaf access port policy group → leaf interface profile</strong></summary>

```hcl
provider "aci" {
  # configured + authenticated by the caller; insecure = false in production
}

# 1) The keystone CDP interface policy — a fabric access-policy leaf object.
module "cdp_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-cdp-interface-policy.git?ref=v1.0.0"
  cdp_interface_policy = { name = "cdp-enabled", description = "Standard CDP-enabled policy" }
}

# 2) A leaf access port policy group that relates to the CDP policy by name.
module "leaf_access_port_pg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-access-port-policy-group.git?ref=v1.0.0"

  leaf_access_port_policy_group = {
    name = "server-facing-pg"
    relation_to_cdp_interface_policy = {
      cdp_interface_policy_name = module.cdp_interface_policy.name
    }
  }
}

# 3) A leaf interface profile that assigns the policy group to physical ports.
module "leaf_interface_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-interface-profile.git?ref=v1.0.0"
  # leaf_interface_profile references module.leaf_access_port_pg.id for its port selectors
}

output "cdp_interface_policy_dn" { value = module.cdp_interface_policy.id }
```

> 🏗️ One CDP interface policy in; a fabric-wide, name-referenced discovery-protocol posture out. Every policy group that needs CDP control wires `module.cdp_interface_policy.name` into its own `relation_to_cdp_interface_policy` — the policy is the single source of identity for that posture.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `cdp_interface_policy` | `object({...})` | ✅ | — | The CDP interface policy: `name` (required, immutable) plus `admin_state` and the metadata tail. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "cdp_interface_policy" {
  type = object({
    name        = string                                     # REQUIRED, immutable (force-new), 1-64 chars
    admin_state = optional(string, "enabled")                # "enabled" or "disabled"
    annotation  = optional(string, "orchestrator:terraform") # ACI annotation marker (kept identifiable)
    name_alias  = optional(string, null)                     # GUI display alias
    description = optional(string, null)                     # free-form description
    owner_key   = optional(string, null)                     # client correlation key
    owner_tag   = optional(string, null)                     # client correlation tag
    annotations = optional(map(string), {})                  # tagAnnotation {key,value} pairs as a {key = value} map
    tags        = optional(map(string), {})                  # tagTag {key,value} pairs as a {key = value} map
  })
  # validation: name is 1-64 chars and matches ^[a-zA-Z0-9_.:-]+$ (ACI naming rules)
  # validation: admin_state is one of "enabled", "disabled" (verified against the live provider schema)
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | CDP interface policy Distinguished Name (`uni/infra/cdpIfP-{name}`) | Primary cross-module reference. |
| `name` | Policy name | Used by policy-group modules that relate by name. |

## 🧠 Architecture Notes

- **One keystone, no children.** `aci_cdp_interface_policy.this` is the single resource. The policy is a leaf object in the fabric access-policy tree; the objects that consume it (interface/port policy groups) are owned by their own modules and reference this policy by name — keeping this module small and composable.
- **No parent DN by design.** The live provider schema exposes no `parent_dn`/`tenant_dn` argument for this resource — it always lands at `uni/infra/cdpIfP-{name}`, so this module takes no parent-DN input at all, unlike tenant-scoped modules.
- **Migrated (plugin-framework) shape.** `annotations` and `tags` are typed attributes, not HCL blocks. The module accepts them as `{ key = value }` maps and converts each to the provider's `[{ key, value }]` list form — ergonomic for callers, faithful to the schema for the provider.
- **Unmanaged when empty.** When `annotations` / `tags` are empty the module passes `null` rather than an empty list, so it never fights provider-computed state or produces a spurious diff.
- **Immutable identity.** `cdp_interface_policy.name` is force-new: a rename destroys and recreates the policy. The two `validation` blocks reject names that violate the ACI length/character rules at plan time, not apply time; the `admin_state` validation rejects any value outside the confirmed enum at plan time.
- **Deprecated attribute avoided.** The live schema still exposes `admin_st` (deprecated) alongside `admin_state`; this module writes only `admin_state` and never sets `admin_st`, avoiding the provider's "Invalid Attribute Combination" error and deprecation warning entirely.
- **Secure by omission.** The minimal call preserves the `orchestrator:terraform` annotation and leaves `admin_state` at the provider's `enabled` default — nothing permissive is created by default.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `cdp_interface_policy.annotation` | `orchestrator:terraform` — Terraform-managed objects stay identifiable in APIC | Extend the marker (e.g. add a team suffix); do not blank it. |
| `cdp_interface_policy.admin_state` | `enabled` — matches the provider default; no silent posture change | Set `"disabled"` explicitly for ports where CDP should not run. |
| `annotations` / `tags` | `{}` — no user metadata managed, no spurious diffs | Populate the maps explicitly. |
| Transport (provider) | This suite instructs callers to set `insecure = false` with CA trust | The provider default is `insecure = true`; do not keep it as a steady state. |
| Secrets | None accepted or emitted | n/a — the policy carries no secret material; credentials are provider config. |

## 🚀 Runbook

```bash
# From the module directory (offline, no credentials, no backend):
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the module by immutable tag: `?ref=v1.0.0` — never a branch.
- This module is plan-only from the library's perspective. A human runs `terraform plan` / `apply` against a sub-production APIC from their own pipeline, with a login scoped to the permissions above. No cloud apply happens here.

## 🧪 Testing

The offline proof gate for this module:

- ✅ `terraform validate` — parses the module, resolves the `cdp_interface_policy` object type, runs the `name` and `admin_state` validations, and confirms every argument exists in the provider schema.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ **Not exercised offline** (only a real `plan` / `apply` against an APIC covers these): APIC-side name-collision checks, the computed DN returned as `id`, and whether a downstream policy group's relation to this policy resolves correctly.

## 💬 Example Output

```text
$ terraform output
id   = "uni/infra/cdpIfP-cdp-enabled"
name = "cdp-enabled"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `cdp_interface_policy.name must be 1-64 characters` | Name is empty or too long | Use a 1-64 character name. |
| `cdp_interface_policy.name may contain only letters, digits, and the characters _ . : -` | Name has spaces or unsupported characters | Remove spaces/special characters (ACI naming rules). |
| `cdp_interface_policy.admin_state must be one of: "enabled", "disabled"` | `admin_state` set to a value outside the closed enum | Use exactly `"enabled"` or `"disabled"`. |
| Changing `name` wants to destroy/recreate the policy | `cdp_interface_policy.name` is immutable (force-new) | Treat a rename as a migration; update any policy-group relation that references the old name. |
| `Post ... 401` / authentication error | Provider not configured or wrong credentials | Configure the `aci` provider with valid credentials and `url`; prefer signature auth for automation. |
| TLS verification error against the APIC | `insecure = false` (correct) but no CA trust | Install the APIC's CA chain in the caller's trust store rather than reverting to `insecure = true`. |

## 🔗 Related Docs

- Cisco ACI provider — [`aci_cdp_interface_policy`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/cdp_interface_policy)
- Cisco ACI provider — [provider configuration & authentication](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs)
- Cisco APIC object model — class `cdpIfPol` (the CDP interface policy).
- Sibling modules: `terraform-aci-lldp-interface-policy`, `terraform-aci-mcp-interface-policy`, `terraform-aci-leaf-access-port-policy-group`, `terraform-aci-leaf-access-bundle-policy-group`, `terraform-aci-spine-access-port-policy-group`.
- This module's `SCOPE.md` — the cross-module contract.

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
