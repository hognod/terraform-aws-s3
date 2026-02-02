################################################################################
# S3 Buckets
################################################################################

output "bucket_ids" {
  description = "Map of bucket names to IDs"
  value       = { for k, v in aws_s3_bucket.main : k => v.id }
}

output "bucket_arns" {
  description = "Map of bucket names to ARNs"
  value       = { for k, v in aws_s3_bucket.main : k => v.arn }
}

output "bucket_domain_names" {
  description = "Map of bucket names to bucket domain names"
  value       = { for k, v in aws_s3_bucket.main : k => v.bucket_domain_name }
}

output "bucket_regional_domain_names" {
  description = "Map of bucket names to bucket regional domain names"
  value       = { for k, v in aws_s3_bucket.main : k => v.bucket_regional_domain_name }
}

output "bucket_hosted_zone_ids" {
  description = "Map of bucket names to Route 53 hosted zone IDs"
  value       = { for k, v in aws_s3_bucket.main : k => v.hosted_zone_id }
}

output "bucket_regions" {
  description = "Map of bucket names to AWS regions"
  value       = { for k, v in aws_s3_bucket.main : k => v.region }
}

################################################################################
# S3 Bucket Versioning
################################################################################

output "bucket_versioning_ids" {
  description = "Map of bucket names to versioning configuration IDs"
  value       = { for k, v in aws_s3_bucket_versioning.main : k => v.id }
}

################################################################################
# S3 Bucket Server-Side Encryption Configuration
################################################################################

output "bucket_sse_ids" {
  description = "Map of bucket names to SSE configuration IDs"
  value       = { for k, v in aws_s3_bucket_server_side_encryption_configuration.main : k => v.id }
}

################################################################################
# S3 Bucket Public Access Block
################################################################################

output "bucket_public_access_block_ids" {
  description = "Map of bucket names to public access block IDs"
  value       = { for k, v in aws_s3_bucket_public_access_block.main : k => v.id }
}

################################################################################
# S3 Bucket Lifecycle Configuration
################################################################################

output "bucket_lifecycle_ids" {
  description = "Map of bucket names to lifecycle configuration IDs"
  value       = { for k, v in aws_s3_bucket_lifecycle_configuration.main : k => v.id }
}

################################################################################
# S3 Bucket Policy
################################################################################

output "bucket_policy_ids" {
  description = "Map of bucket names to bucket policy IDs"
  value       = { for k, v in aws_s3_bucket_policy.main : k => v.id }
}

################################################################################
# S3 Bucket CORS Configuration
################################################################################

output "bucket_cors_ids" {
  description = "Map of bucket names to CORS configuration IDs"
  value       = { for k, v in aws_s3_bucket_cors_configuration.main : k => v.id }
}

################################################################################
# S3 Bucket Logging
################################################################################

output "bucket_logging_ids" {
  description = "Map of bucket names to logging configuration IDs"
  value       = { for k, v in aws_s3_bucket_logging.main : k => v.id }
}

################################################################################
# S3 Bucket Object Lock Configuration
################################################################################

output "bucket_object_lock_ids" {
  description = "Map of bucket names to object lock configuration IDs"
  value       = { for k, v in aws_s3_bucket_object_lock_configuration.main : k => v.id }
}
