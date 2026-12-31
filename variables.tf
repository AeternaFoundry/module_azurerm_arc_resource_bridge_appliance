variable "arc_resource_bridge_appliances" {
  description = <<EOT
Map of arc_resource_bridge_appliances, attributes below
Required:
    - distro
    - infrastructure_provider
    - location
    - name
    - resource_group_name
    - identity (block):
        - type (required)
Optional:
    - public_key_base64
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    distro                  = string
    infrastructure_provider = string
    location                = string
    name                    = string
    resource_group_name     = string
    public_key_base64       = optional(string)
    tags                    = optional(map(string))
    identity = object({
      type = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.arc_resource_bridge_appliances : (
        (length(v.name) >= 1 && length(v.name) <= 260) && (can(regex("[^+#%&'?/,%\\\\]+$", v.name)))
      )
    ])
    error_message = "all of: must be between 1 and 260 characters; any of '+', '#', '%', '&', ''', '?', '/', ',', '%', '&', '\\', are not allowed"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_resource_bridge_appliances : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_resource_bridge_appliances : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_resource_bridge_appliances : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_resource_bridge_appliances : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_resource_bridge_appliances : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_resource_bridge_appliances : (
        contains(["AKSEdge"], v.distro)
      )
    ])
    error_message = "must be one of: \"AKSEdge\""
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_resource_bridge_appliances : (
        contains(["SystemAssigned"], v.identity.type)
      )
    ])
    error_message = "must be one of: \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_resource_bridge_appliances : (
        contains(["HCI", "SCVMM", "VMWare"], v.infrastructure_provider)
      )
    ])
    error_message = "must be one of: \"HCI\", \"SCVMM\", \"VMWare\""
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_resource_bridge_appliances : (
        v.public_key_base64 == null || (can(base64decode(v.public_key_base64)))
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_resource_bridge_appliances : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

