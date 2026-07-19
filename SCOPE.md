# SCOPE.md — terraform-aci-cdp-interface-policy

## Design intent

This module manages a single Cisco ACI **CDP interface policy** (`aci_cdp_interface_policy`, class
`cdpIfPol`, DN `uni/infra/cdpIfP-{name}`) — a fabric access (infrastructure) policy that controls whether
the Cisco Discovery Protocol is enabled on the fabric ports it is assigned to. The policy owns no
configuration beyond its own identity, administrative state, and metadata tail; its purpose is to be
referenced by name from interface/port policy groups elsewhere in the access-policy model. This module keeps
that policy small, identifiable (the `orchestrator:terraform` annotation is preserved), and secure by
default, and emits the policy DN for downstream reference.

## In scope

- `aci_cdp_interface_policy.this` — the CDP interface policy (single keystone). Includes the metadata tail
  (`annotation`, `name_alias`, `description`, `owner_key`, `owner_tag`), the `annotations` / `tags` key-value
  lists, and the `admin_state` administrative-state toggle.

## Out of scope / consumed by DN

- The **fabric** itself (`uni/infra`) is not managed here — the policy is created directly under it and
  takes no parent DN variable.
- **Interface/port policy groups** (leaf access port policy group, leaf access bundle policy group, spine
  access port policy group, etc.) that bind this policy to physical interfaces are owned by their own
  modules; they consume this module's `id` (DN) or `name` output as their CDP-policy relation input.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `cdp_interface_policy` | `object({ name, admin_state, annotation, name_alias, description, owner_key, owner_tag, annotations, tags })` | caller |

The CDP interface policy is a fabric-infrastructure object — it takes **no** parent DN (it is created
directly under `uni/infra`), and it never takes credentials or the APIC URL (those are provider/caller
configuration).

## 🔑 Required APIC Roles & Privileges

- **Create / delete a CDP interface policy:** the `admin` role, or a custom role with **write** privilege
  on the `fabric-connectivity` (or broader `infra`) policy domain — CDP interface policies live in the
  fabric access-policy tree, not inside a tenant's security domain.
- **Day-2 management:** may be delegated to a custom role scoped to **write** on fabric access-policy
  objects (`infraInfra` subtree).
- **Referencing interface/port policy groups:** need **read** on this policy to bind it by name.

## Cisco ACI Prerequisites

- A reachable APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, configured and
  authenticated by the caller (never in this module).
- In production, the provider set with `insecure = false` and proper CA trust (the provider default
  `insecure = true` is not a safe steady state).
- No parent object is required to exist first — the policy is created directly under the fabric-wide
  `uni/infra` container.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | CDP interface policy DN (`uni/infra/cdpIfP-{name}`) | interface/port policy group modules (leaf access port policy group, leaf access bundle policy group, spine access port policy group) |
| `name` | Policy name | composition / audit |

## Provider gotchas

- `name` is immutable (force-new) — a change replaces the policy; any policy group still referencing it by
  name is affected on the next apply.
- `admin_st` is a **deprecated** flat attribute retained from before this resource's migration to the
  plugin-framework; the live provider schema errors with "Invalid Attribute Combination" if both `admin_st`
  and `admin_state` are set, and emits a deprecation warning on `admin_st` alone. This module exposes only
  the current `admin_state` attribute.
- `admin_state` is a closed enum: `"enabled"` or `"disabled"` (verified against the live provider schema
  via its validator error). The provider default is `"enabled"`.
- `aci_cdp_interface_policy` is a migrated (plugin-framework) resource: `annotations` / `tags` are typed
  `{key, value}` lists, assigned with `=`, not as HCL blocks.
- `annotation` (singular, the orchestrator marker) and `annotations` (plural, the tagAnnotation list) are
  distinct fields — both are managed here.
- Password authentication is subject to APIC login-rate thresholds; signature-based (X.509) auth is
  preferred for automation.

## Design decisions

- Per this module suite's standalone-keystone convention, the single resource is
  `aci_cdp_interface_policy.this` and the policy `id` (its DN) is emitted first for cross-module wiring.
- Per this suite's secure-by-default convention, the minimal call preserves the `orchestrator:terraform`
  annotation, leaves `admin_state` at the provider's `enabled` default, and manages no user metadata —
  nothing permissive by omission.
- Per this suite's type-is-the-contract convention, `annotations` / `tags` are accepted as `{key = value}`
  maps (unique keys by construction) and converted to the provider's list shape, `name` is
  length/character validated at plan time, and `admin_state` is enum-validated against the live provider
  schema.
- Per this suite's scope convention, the policy takes no parent DN (it is a fabric/access-scoped object
  directly under `uni/infra`) and no provider configuration — authentication is the caller's concern.
