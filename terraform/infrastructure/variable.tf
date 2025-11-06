variable "region" {
  type        = string
  description = "region"
}

variable "stage" {
  type        = string
  description = "stage(環境)名、今後使うものと合わせる"
}

variable "domain" {
  type        = string
  description = "domain名"
}

variable "route53_zone_id" {
  type        = string
  description = "route53_zone_id"
}

variable "github_owner" {
  type        = string
  description = "GitHub organization or user name"
}

variable "github_repo" {
  type        = string
  description = "GitHub repository name"
}

variable "enable_github_actions_debug" {
  type        = bool
  default     = false
  description = "If true, debug GitHub Actions with act on local."
}

variable "remote_state_bucket_name" {
  type        = string
  default     = null
  nullable    = true
  description = "If use GitHub Actions, set the S3 bucket name for remote state."
}