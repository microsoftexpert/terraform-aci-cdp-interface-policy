variable "cdp_interface_policy" {
  description = <<-EOT
    The ACI CDP interface policy to manage (resource aci_cdp_interface_policy,
    class cdpIfPol, DN uni/infra/cdpIfP-{name}).

    A CDP interface policy is a fabric access (infrastructure) policy that
    controls whether the Cisco Discovery Protocol is enabled on the fabric
    ports the policy is assigned to. It has no ACI parent of its own — it is
    created directly under the fabric-wide `uni/infra` container and is
    referenced by name from interface/port policy groups (leaf access port
    policy group, leaf access bundle policy group, etc.), never nested under a
    tenant. The minimal call (only `name`) produces the safe object: CDP stays
    at the provider's `enabled` default, and the Terraform orchestrator
    annotation is preserved so the object is identifiable in APIC.

    object({
      name        = string                                     # REQUIRED. Policy name; immutable — a change forces replacement. 1-64 chars.
      admin_state = optional(string, "enabled")                # CDP administrative state: "enabled" or "disabled".
      annotation  = optional(string, "orchestrator:terraform") # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
      name_alias  = optional(string, null)                     # Display alias shown in the APIC GUI.
      description = optional(string, null)                     # Free-form description.
      owner_key   = optional(string, null)                     # Client key for entity correlation.
      owner_tag   = optional(string, null)                     # Client tag (e.g. who/what created the object).
      annotations = optional(map(string), {})                  # ACI tagAnnotation {key,value} pairs, given as a {key = value} map. Empty manages none.
      tags        = optional(map(string), {})                  # ACI tagTag {key,value} pairs, given as a {key = value} map. Empty manages none.
    })
  EOT

  type = object({
    name        = string
    admin_state = optional(string, "enabled")
    annotation  = optional(string, "orchestrator:terraform")
    name_alias  = optional(string, null)
    description = optional(string, null)
    owner_key   = optional(string, null)
    owner_tag   = optional(string, null)
    annotations = optional(map(string), {})
    tags        = optional(map(string), {})
  })

  validation {
    condition     = length(var.cdp_interface_policy.name) >= 1 && length(var.cdp_interface_policy.name) <= 64
    error_message = "cdp_interface_policy.name must be 1-64 characters (the ACI managed-object name limit)."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.cdp_interface_policy.name))
    error_message = "cdp_interface_policy.name may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }

  validation {
    condition     = contains(["enabled", "disabled"], var.cdp_interface_policy.admin_state)
    error_message = "cdp_interface_policy.admin_state must be one of: \"enabled\", \"disabled\" (verified against the live provider schema)."
  }
}
