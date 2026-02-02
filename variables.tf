################################################################################
# S3 Buckets
################################################################################

variable "bucket_names" {
  description = <<-EOF
    List of S3 bucket names.
    Example: ["my-app-bucket", "my-logs-bucket"]
  EOF
  type        = list(string)
  default     = []
}

variable "bucket_force_destroy" {
  description = <<-EOF
    List of force_destroy values for each bucket. Must match the order of bucket_names.
    When true, all objects will be deleted when destroying the bucket.
    Example: [false, true]
  EOF
  type        = list(bool)
  default     = []
}

variable "bucket_object_lock_enabled" {
  description = <<-EOF
    List of object_lock_enabled values for each bucket. Must match the order of bucket_names.
    Example: [false, false]
  EOF
  type        = list(bool)
  default     = []
}

variable "bucket_tags" {
  description = <<-EOF
    Map of bucket names to additional tags.
    Example: {
      "my-app-bucket"  = { "Purpose" = "application" }
      "my-logs-bucket" = { "Purpose" = "logging" }
    }
  EOF
  type        = map(map(string))
  default     = {}
}

################################################################################
# S3 Bucket Versioning
################################################################################

variable "versioning_status" {
  description = <<-EOF
    Map of bucket names to versioning status.
    Valid values: "Enabled", "Suspended", "Disabled"
    Example: {
      "my-app-bucket"  = "Enabled"
      "my-logs-bucket" = "Disabled"
    }
  EOF
  type        = map(string)
  default     = {}
}

variable "versioning_mfa_delete" {
  description = <<-EOF
    Map of bucket names to MFA delete status.
    Valid values: "Enabled", "Disabled"
    Example: {
      "my-app-bucket" = "Disabled"
    }
  EOF
  type        = map(string)
  default     = {}
}

################################################################################
# S3 Bucket Server-Side Encryption
################################################################################

variable "sse_algorithm" {
  description = <<-EOF
    Map of bucket names to SSE algorithm.
    Valid values: "AES256", "aws:kms", "aws:kms:dsse"
    Example: {
      "my-app-bucket"  = "aws:kms"
      "my-logs-bucket" = "AES256"
    }
  EOF
  type        = map(string)
  default     = {}
}

variable "sse_kms_master_key_id" {
  description = <<-EOF
    Map of bucket names to KMS master key ID for SSE.
    Example: {
      "my-app-bucket" = "arn:aws:kms:ap-northeast-2:123456789012:key/12345678-1234-1234-1234-123456789012"
    }
  EOF
  type        = map(string)
  default     = {}
}

variable "sse_bucket_key_enabled" {
  description = <<-EOF
    Map of bucket names to bucket key enabled status.
    Example: {
      "my-app-bucket" = true
    }
  EOF
  type        = map(bool)
  default     = {}
}

################################################################################
# S3 Bucket Public Access Block
################################################################################

variable "block_public_acls" {
  description = <<-EOF
    Map of bucket names to block_public_acls setting.
    Example: {
      "my-app-bucket"  = true
      "my-logs-bucket" = true
    }
  EOF
  type        = map(bool)
  default     = {}
}

variable "block_public_policy" {
  description = <<-EOF
    Map of bucket names to block_public_policy setting.
    Example: {
      "my-app-bucket"  = true
      "my-logs-bucket" = true
    }
  EOF
  type        = map(bool)
  default     = {}
}

variable "ignore_public_acls" {
  description = <<-EOF
    Map of bucket names to ignore_public_acls setting.
    Example: {
      "my-app-bucket"  = true
      "my-logs-bucket" = true
    }
  EOF
  type        = map(bool)
  default     = {}
}

variable "restrict_public_buckets" {
  description = <<-EOF
    Map of bucket names to restrict_public_buckets setting.
    Example: {
      "my-app-bucket"  = true
      "my-logs-bucket" = true
    }
  EOF
  type        = map(bool)
  default     = {}
}

################################################################################
# S3 Bucket Lifecycle Configuration
################################################################################

variable "lifecycle_rules" {
  description = <<-EOF
    Map of bucket names to list of lifecycle rules.
    Example: {
      "my-logs-bucket" = [
        {
          id      = "expire-old-logs"
          enabled = true
          prefix  = "logs/"
          expiration = {
            days = 90
          }
          noncurrent_version_expiration = {
            noncurrent_days = 30
          }
          transitions = [
            {
              days          = 30
              storage_class = "STANDARD_IA"
            },
            {
              days          = 60
              storage_class = "GLACIER"
            }
          ]
        }
      ]
    }
  EOF
  type = map(list(object({
    id      = string
    enabled = optional(bool, true)
    prefix  = optional(string)
    filter = optional(object({
      prefix                   = optional(string)
      object_size_greater_than = optional(number)
      object_size_less_than    = optional(number)
      tags                     = optional(map(string))
    }))
    expiration = optional(object({
      days                         = optional(number)
      date                         = optional(string)
      expired_object_delete_marker = optional(bool)
    }))
    noncurrent_version_expiration = optional(object({
      noncurrent_days           = optional(number)
      newer_noncurrent_versions = optional(number)
    }))
    transitions = optional(list(object({
      days          = optional(number)
      date          = optional(string)
      storage_class = string
    })))
    noncurrent_version_transitions = optional(list(object({
      noncurrent_days           = optional(number)
      newer_noncurrent_versions = optional(number)
      storage_class             = string
    })))
    abort_incomplete_multipart_upload = optional(object({
      days_after_initiation = number
    }))
  })))
  default = {}
}

################################################################################
# S3 Bucket Policy
################################################################################

variable "bucket_policies" {
  description = <<-EOF
    Map of bucket names to bucket policy JSON strings.
    Example: {
      "my-app-bucket" = jsonencode({
        Version = "2012-10-17"
        Statement = [
          {
            Sid       = "AllowSSLRequestsOnly"
            Effect    = "Deny"
            Principal = "*"
            Action    = "s3:*"
            Resource  = ["arn:aws:s3:::my-app-bucket", "arn:aws:s3:::my-app-bucket/*"]
            Condition = {
              Bool = { "aws:SecureTransport" = "false" }
            }
          }
        ]
      })
    }
  EOF
  type        = map(string)
  default     = {}
}

################################################################################
# S3 Bucket CORS Configuration
################################################################################

variable "cors_rules" {
  description = <<-EOF
    Map of bucket names to list of CORS rules.
    Example: {
      "my-app-bucket" = [
        {
          allowed_headers = ["*"]
          allowed_methods = ["GET", "PUT", "POST"]
          allowed_origins = ["https://example.com"]
          expose_headers  = ["ETag"]
          max_age_seconds = 3000
        }
      ]
    }
  EOF
  type = map(list(object({
    allowed_headers = optional(list(string))
    allowed_methods = list(string)
    allowed_origins = list(string)
    expose_headers  = optional(list(string))
    id              = optional(string)
    max_age_seconds = optional(number)
  })))
  default = {}
}

################################################################################
# S3 Bucket Logging
################################################################################

variable "logging_target_bucket" {
  description = <<-EOF
    Map of bucket names to target bucket for access logging.
    Example: {
      "my-app-bucket" = "my-logs-bucket"
    }
  EOF
  type        = map(string)
  default     = {}
}

variable "logging_target_prefix" {
  description = <<-EOF
    Map of bucket names to target prefix for access logging.
    Example: {
      "my-app-bucket" = "s3-access-logs/my-app-bucket/"
    }
  EOF
  type        = map(string)
  default     = {}
}

################################################################################
# S3 Bucket Object Lock Configuration
################################################################################

variable "object_lock_mode" {
  description = <<-EOF
    Map of bucket names to object lock retention mode.
    Valid values: "GOVERNANCE", "COMPLIANCE"
    Example: {
      "my-app-bucket" = "GOVERNANCE"
    }
  EOF
  type        = map(string)
  default     = {}
}

variable "object_lock_days" {
  description = <<-EOF
    Map of bucket names to object lock retention days.
    Example: {
      "my-app-bucket" = 30
    }
  EOF
  type        = map(number)
  default     = {}
}

variable "object_lock_years" {
  description = <<-EOF
    Map of bucket names to object lock retention years.
    Example: {
      "my-app-bucket" = 1
    }
  EOF
  type        = map(number)
  default     = {}
}

################################################################################
# Common
################################################################################

variable "tags" {
  description = <<-EOF
    Tags to apply to all resources.
    Example: {
      Environment = "dev"
      Project     = "my-project"
      ManagedBy   = "terraform"
    }
  EOF
  type        = map(string)
  default     = {}
}
