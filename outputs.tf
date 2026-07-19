output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the CDP interface policy — uni/infra/cdpIfP-{name}.
    This is the primary cross-module reference: interface/port policy groups
    (leaf access port policy group, leaf access bundle policy group, etc.)
    reference this policy by name when they wire a relation to it.
  EOT
  value       = aci_cdp_interface_policy.this.id
}

output "name" {
  description = "The CDP interface policy name (cdpIfPol.name)."
  value       = aci_cdp_interface_policy.this.name
}
