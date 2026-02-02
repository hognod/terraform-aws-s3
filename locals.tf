locals {
  ################################################################################
  # S3 Buckets
  ################################################################################

  buckets = {
    for idx, name in var.bucket_names : name => {
      force_destroy       = length(var.bucket_force_destroy) > idx ? var.bucket_force_destroy[idx] : false
      object_lock_enabled = length(var.bucket_object_lock_enabled) > idx ? var.bucket_object_lock_enabled[idx] : false
      tags                = lookup(var.bucket_tags, name, {})
    }
  }

  ################################################################################
  # S3 Bucket Versioning
  ################################################################################

  versioning = {
    for name in var.bucket_names : name => {
      status     = lookup(var.versioning_status, name, null)
      mfa_delete = lookup(var.versioning_mfa_delete, name, null)
    } if lookup(var.versioning_status, name, null) != null
  }

  ################################################################################
  # S3 Bucket Server-Side Encryption
  ################################################################################

  sse = {
    for name in var.bucket_names : name => {
      algorithm          = lookup(var.sse_algorithm, name, "AES256")
      kms_master_key_id  = lookup(var.sse_kms_master_key_id, name, null)
      bucket_key_enabled = lookup(var.sse_bucket_key_enabled, name, null)
    } if lookup(var.sse_algorithm, name, null) != null
  }

  ################################################################################
  # S3 Bucket Public Access Block
  ################################################################################

  public_access_block = {
    for name in var.bucket_names : name => {
      block_public_acls       = lookup(var.block_public_acls, name, true)
      block_public_policy     = lookup(var.block_public_policy, name, true)
      ignore_public_acls      = lookup(var.ignore_public_acls, name, true)
      restrict_public_buckets = lookup(var.restrict_public_buckets, name, true)
    }
  }

  ################################################################################
  # S3 Bucket Lifecycle Configuration
  ################################################################################

  lifecycle = {
    for name in var.bucket_names : name => {
      rules = lookup(var.lifecycle_rules, name, [])
    } if length(lookup(var.lifecycle_rules, name, [])) > 0
  }

  ################################################################################
  # S3 Bucket Policy
  ################################################################################

  bucket_policy = {
    for name in var.bucket_names : name => {
      policy = lookup(var.bucket_policies, name, null)
    } if lookup(var.bucket_policies, name, null) != null
  }

  ################################################################################
  # S3 Bucket CORS Configuration
  ################################################################################

  cors = {
    for name in var.bucket_names : name => {
      rules = lookup(var.cors_rules, name, [])
    } if length(lookup(var.cors_rules, name, [])) > 0
  }

  ################################################################################
  # S3 Bucket Logging
  ################################################################################

  logging = {
    for name in var.bucket_names : name => {
      target_bucket = lookup(var.logging_target_bucket, name, null)
      target_prefix = lookup(var.logging_target_prefix, name, null)
    } if lookup(var.logging_target_bucket, name, null) != null
  }

  ################################################################################
  # S3 Bucket Object Lock Configuration
  ################################################################################

  object_lock = {
    for name in var.bucket_names : name => {
      mode  = lookup(var.object_lock_mode, name, null)
      days  = lookup(var.object_lock_days, name, null)
      years = lookup(var.object_lock_years, name, null)
    } if lookup(var.object_lock_mode, name, null) != null
  }
}
