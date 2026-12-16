variable "virtual_hub_routing_intents" {
  description = <<EOT
Map of virtual_hub_routing_intents, attributes below
Required:
    - name
    - virtual_hub_id
    - routing_policy (block):
        - destinations (required)
        - name (required)
        - next_hop (required)
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name           = string
    virtual_hub_id = string
    routing_policy = list(object({
      destinations = list(string)
      name         = string
      next_hop     = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.virtual_hub_routing_intents : (
        length(v.routing_policy) >= 1
      )
    ])
    error_message = "Each routing_policy list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_hub_routing_intents : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_hub_routing_intents : (
        can(regex("^(/[^/]+/[^/]+)+$", v.virtual_hub_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_hub_routing_intents : (
        alltrue([for item in v.routing_policy : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_hub_routing_intents : (
        alltrue([for item in v.routing_policy : (alltrue([for x in item.destinations : contains(["Internet", "PrivateTraffic"], x)]))])
      )
    ])
    error_message = "must be one of: \"Internet\", \"PrivateTraffic\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_hub_routing_intents : (
        alltrue([for item in v.routing_policy : (can(regex("^(/[^/]+/[^/]+)+$", item.next_hop)))])
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
}

