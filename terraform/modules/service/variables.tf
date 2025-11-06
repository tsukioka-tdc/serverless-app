variable "function_name" {
  type = string
}

variable "role_name" {
  description = "role_name"
  type        = string
  default     = null
}

variable "role_attach_log_policy" {
  type     = bool
  default  = false
  nullable = true
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "code_config" {
  type = object({
    image = optional(object({
      uri               = string
      command           = optional(list(string))
      entry_point       = optional(list(string))
      working_directory = optional(string)
    }))
    zip = optional(object({
      s3_uri = string
    }), null)
    handler     = optional(string)
    timeout     = optional(number, 29)
    memory_size = optional(number, 128)
  })

  validation {
    condition = (
      (var.code_config.image != null && var.code_config.zip == null) ||
      (var.code_config.image == null && var.code_config.zip != null)
    )
    error_message = "image xor zip"
  }

  #なんかうまく機能しない
  # validation {
  #   condition = (
  #     lookup(var.code_config, "zip", null) != null
  #   )
  #   error_message = "zip is not supported. "
  # }
}

variable "environment" {
  type    = map(string)
  default = {}
}

variable "vpc_config" {
  type = object({
    ipv6_allowed_for_dual_stack = optional(bool, false)
    security_group_ids          = list(string)
    subnet_ids                  = list(string)
  })
  default  = null
  nullable = true
}

variable "api_config" {
  type = object({
    name = string
    # example /{any+}
    path           = string
    logging_enable = optional(bool, false)
    cors_configuration = optional(object({
      allow_credentials = optional(set(string))
      allow_headers     = optional(set(string))
      allow_methods     = optional(set(string))
      allow_origins     = optional(set(string))
      expose_headers    = optional(set(string))
      max_age           = optional(number)
    }))

    authorizer = optional(object({
      name   = string
      header = optional(list(string), ["Authorization"])

      # Oneof
      cognito = optional(object({
        userpoolId        = string
        region            = string
        allowClientIdList = list(string)
      }))
    }))

    custom_domain = optional(object({
      domain_name             = string
      certificate_arn         = string
      route53_zone_id         = optional(string)
      enable_default_endpoint = optional(bool, false)
    }))
  })

  validation {
    condition = (
      var.api_config.authorizer == null || (
        # nested validate
        try(var.api_config.authorizer.cognito, null) != null
      )
    )
    error_message = "require oneof authorizer object"
  }
}

variable "project" {
  type        = string
  description = "プロジェクト名及びプレフィックス"
}

variable "stage" {
  type        = string
  description = "プロジェクト名及びプレフィックス"
}

variable "region" {
  type        = string
  description = "region"
}