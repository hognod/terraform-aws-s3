################################################################################
# S3 Buckets
################################################################################

resource "aws_s3_bucket" "main" {
  for_each = local.buckets

  bucket              = each.key
  force_destroy       = each.value.force_destroy
  object_lock_enabled = each.value.object_lock_enabled

  tags = merge(
    var.tags,
    each.value.tags,
    {
      Name = each.key
    }
  )
}

################################################################################
# S3 Bucket Versioning
################################################################################

resource "aws_s3_bucket_versioning" "main" {
  for_each = local.versioning

  bucket = aws_s3_bucket.main[each.key].id

  versioning_configuration {
    status     = each.value.status
    mfa_delete = each.value.mfa_delete
  }
}

################################################################################
# S3 Bucket Server-Side Encryption Configuration
################################################################################

resource "aws_s3_bucket_server_side_encryption_configuration" "main" {
  for_each = local.sse

  bucket = aws_s3_bucket.main[each.key].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = each.value.algorithm
      kms_master_key_id = each.value.kms_master_key_id
    }
    bucket_key_enabled = each.value.bucket_key_enabled
  }
}

################################################################################
# S3 Bucket Public Access Block
################################################################################

resource "aws_s3_bucket_public_access_block" "main" {
  for_each = local.public_access_block

  bucket = aws_s3_bucket.main[each.key].id

  block_public_acls       = each.value.block_public_acls
  block_public_policy     = each.value.block_public_policy
  ignore_public_acls      = each.value.ignore_public_acls
  restrict_public_buckets = each.value.restrict_public_buckets
}

################################################################################
# S3 Bucket Lifecycle Configuration
################################################################################

resource "aws_s3_bucket_lifecycle_configuration" "main" {
  for_each = local.lifecycle

  bucket = aws_s3_bucket.main[each.key].id

  dynamic "rule" {
    for_each = each.value.rules

    content {
      id     = rule.value.id
      status = rule.value.enabled ? "Enabled" : "Disabled"

      dynamic "filter" {
        for_each = rule.value.filter != null ? [rule.value.filter] : (rule.value.prefix != null ? [{ prefix = rule.value.prefix }] : [])

        content {
          prefix                   = filter.value.prefix
          object_size_greater_than = lookup(filter.value, "object_size_greater_than", null)
          object_size_less_than    = lookup(filter.value, "object_size_less_than", null)

          dynamic "tag" {
            for_each = lookup(filter.value, "tags", null) != null ? filter.value.tags : {}

            content {
              key   = tag.key
              value = tag.value
            }
          }
        }
      }

      dynamic "expiration" {
        for_each = rule.value.expiration != null ? [rule.value.expiration] : []

        content {
          days                         = expiration.value.days
          date                         = expiration.value.date
          expired_object_delete_marker = expiration.value.expired_object_delete_marker
        }
      }

      dynamic "noncurrent_version_expiration" {
        for_each = rule.value.noncurrent_version_expiration != null ? [rule.value.noncurrent_version_expiration] : []

        content {
          noncurrent_days           = noncurrent_version_expiration.value.noncurrent_days
          newer_noncurrent_versions = noncurrent_version_expiration.value.newer_noncurrent_versions
        }
      }

      dynamic "transition" {
        for_each = rule.value.transitions != null ? rule.value.transitions : []

        content {
          days          = transition.value.days
          date          = transition.value.date
          storage_class = transition.value.storage_class
        }
      }

      dynamic "noncurrent_version_transition" {
        for_each = rule.value.noncurrent_version_transitions != null ? rule.value.noncurrent_version_transitions : []

        content {
          noncurrent_days           = noncurrent_version_transition.value.noncurrent_days
          newer_noncurrent_versions = noncurrent_version_transition.value.newer_noncurrent_versions
          storage_class             = noncurrent_version_transition.value.storage_class
        }
      }

      dynamic "abort_incomplete_multipart_upload" {
        for_each = rule.value.abort_incomplete_multipart_upload != null ? [rule.value.abort_incomplete_multipart_upload] : []

        content {
          days_after_initiation = abort_incomplete_multipart_upload.value.days_after_initiation
        }
      }
    }
  }

  depends_on = [aws_s3_bucket_versioning.main]
}

################################################################################
# S3 Bucket Policy
################################################################################

resource "aws_s3_bucket_policy" "main" {
  for_each = local.bucket_policy

  bucket = aws_s3_bucket.main[each.key].id
  policy = each.value.policy

  depends_on = [aws_s3_bucket_public_access_block.main]
}

################################################################################
# S3 Bucket CORS Configuration
################################################################################

resource "aws_s3_bucket_cors_configuration" "main" {
  for_each = local.cors

  bucket = aws_s3_bucket.main[each.key].id

  dynamic "cors_rule" {
    for_each = each.value.rules

    content {
      id              = cors_rule.value.id
      allowed_headers = cors_rule.value.allowed_headers
      allowed_methods = cors_rule.value.allowed_methods
      allowed_origins = cors_rule.value.allowed_origins
      expose_headers  = cors_rule.value.expose_headers
      max_age_seconds = cors_rule.value.max_age_seconds
    }
  }
}

################################################################################
# S3 Bucket Logging
################################################################################

resource "aws_s3_bucket_logging" "main" {
  for_each = local.logging

  bucket = aws_s3_bucket.main[each.key].id

  target_bucket = each.value.target_bucket
  target_prefix = each.value.target_prefix
}

################################################################################
# S3 Bucket Object Lock Configuration
################################################################################

resource "aws_s3_bucket_object_lock_configuration" "main" {
  for_each = local.object_lock

  bucket = aws_s3_bucket.main[each.key].id

  rule {
    default_retention {
      mode  = each.value.mode
      days  = each.value.days
      years = each.value.years
    }
  }
}
