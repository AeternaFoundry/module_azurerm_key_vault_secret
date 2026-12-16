variable "key_vault_secrets" {
  description = <<EOT
Map of key_vault_secrets, attributes below
Required:
    - key_vault_id
    - name
Optional:
    - content_type
    - expiration_date
    - not_before_date
    - tags
    - value
    - value_key_vault_id (with value_key_vault_secret_name, reads value from Key Vault instead)
    - value_key_vault_secret_name (with value_key_vault_id, reads value from Key Vault instead)
    - value_wo
    - value_wo_version
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    key_vault_id                = string
    name                        = string
    content_type                = optional(string)
    expiration_date             = optional(string)
    not_before_date             = optional(string)
    tags                        = optional(map(string))
    value                       = optional(string)
    value_key_vault_id          = optional(string)
    value_key_vault_secret_name = optional(string)
    value_wo                    = optional(string)
    value_wo_version            = optional(number)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.key_vault_secrets : (
        (v.value_key_vault_id == null) == (v.value_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both value_key_vault_id and value_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.key_vault_secrets : (
        length(v.name) <= 127
      )
    ])
    error_message = "[from keyvault.ValidateNestedItemName: invalid when len(value) > 127]"
  }
  validation {
    condition = alltrue([
      for k, v in var.key_vault_secrets : (
        v.value_wo_version == null || (v.value_wo_version >= 1)
      )
    ])
    error_message = "must be at least 1"
  }
  # Note: 10 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

