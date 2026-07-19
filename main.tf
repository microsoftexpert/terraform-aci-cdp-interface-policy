# ── Keystone: the CDP interface policy ──────────────────────────────────────
# The CDP interface policy (cdpIfPol) is a fabric access (infrastructure)
# policy; its id is the Distinguished Name (DN) uni/infra/cdpIfP-{name}. It
# takes no ACI parent variable — it is created directly under the fabric-wide
# uni/infra container and is consumed by name from interface/port policy
# groups elsewhere in the access-policy model. `name` is immutable — a change
# forces a new policy.
resource "aci_cdp_interface_policy" "this" {
  name = var.cdp_interface_policy.name

  admin_state = var.cdp_interface_policy.admin_state
  annotation  = var.cdp_interface_policy.annotation
  name_alias  = var.cdp_interface_policy.name_alias
  description = var.cdp_interface_policy.description
  owner_key   = var.cdp_interface_policy.owner_key
  owner_tag   = var.cdp_interface_policy.owner_tag

  # ACI metadata lists (tagAnnotation / tagTag). Accepted as {key = value} maps
  # for ergonomics and converted to the provider's {key, value} object shape.
  # Left unmanaged (null) when empty so the module never fights
  # provider-computed state.
  annotations = length(var.cdp_interface_policy.annotations) > 0 ? [
    for k, v in var.cdp_interface_policy.annotations : { key = k, value = v }
  ] : null
  tags = length(var.cdp_interface_policy.tags) > 0 ? [
    for k, v in var.cdp_interface_policy.tags : { key = k, value = v }
  ] : null
}
