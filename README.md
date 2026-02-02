# terraform-aws-s3

AWS S3 버킷과 관련 리소스를 생성하고 관리하는 Terraform 모듈입니다.

## 포함된 리소스

- S3 Buckets
- S3 Bucket Versioning
- S3 Bucket Server-Side Encryption Configuration
- S3 Bucket Public Access Block
- S3 Bucket Lifecycle Configuration
- S3 Bucket Policy
- S3 Bucket CORS Configuration
- S3 Bucket Logging
- S3 Bucket Object Lock Configuration

## 사용법

### 기본 사용 예시

```hcl
module "s3" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-s3.git"

  bucket_names = ["my-app-bucket"]

  # Versioning
  versioning_status = {
    "my-app-bucket" = "Enabled"
  }

  # Server-Side Encryption (AES256)
  sse_algorithm = {
    "my-app-bucket" = "AES256"
  }

  tags = {
    Environment = "dev"
    Project     = "my-project"
  }
}
```

### KMS 암호화 버킷 설정 예시

```hcl
module "s3" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-s3.git"

  bucket_names = ["my-secure-bucket"]

  # Versioning
  versioning_status = {
    "my-secure-bucket" = "Enabled"
  }

  # Server-Side Encryption (KMS)
  sse_algorithm = {
    "my-secure-bucket" = "aws:kms"
  }
  sse_kms_master_key_id = {
    "my-secure-bucket" = "arn:aws:kms:ap-northeast-2:123456789012:key/12345678-1234-1234-1234-123456789012"
  }
  sse_bucket_key_enabled = {
    "my-secure-bucket" = true
  }

  tags = {
    Environment = "production"
    Security    = "high"
  }
}
```

### 다중 버킷 설정 예시

```hcl
module "s3" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-s3.git"

  bucket_names         = ["my-app-bucket", "my-logs-bucket", "my-backup-bucket"]
  bucket_force_destroy = [false, true, false]

  # Versioning
  versioning_status = {
    "my-app-bucket"    = "Enabled"
    "my-logs-bucket"   = "Disabled"
    "my-backup-bucket" = "Enabled"
  }

  # Server-Side Encryption
  sse_algorithm = {
    "my-app-bucket"    = "AES256"
    "my-logs-bucket"   = "AES256"
    "my-backup-bucket" = "aws:kms"
  }

  bucket_tags = {
    "my-app-bucket"    = { "Purpose" = "application" }
    "my-logs-bucket"   = { "Purpose" = "logging" }
    "my-backup-bucket" = { "Purpose" = "backup" }
  }

  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}
```

### Lifecycle 규칙 설정 예시

```hcl
module "s3" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-s3.git"

  bucket_names = ["my-logs-bucket"]

  # Versioning
  versioning_status = {
    "my-logs-bucket" = "Enabled"
  }

  # Server-Side Encryption
  sse_algorithm = {
    "my-logs-bucket" = "AES256"
  }

  # Lifecycle Rules
  lifecycle_rules = {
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
      },
      {
        id      = "abort-incomplete-uploads"
        enabled = true
        abort_incomplete_multipart_upload = {
          days_after_initiation = 7
        }
      }
    ]
  }

  tags = {
    Environment = "production"
  }
}
```

### 버킷 정책 설정 예시

```hcl
module "s3" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-s3.git"

  bucket_names = ["my-secure-bucket"]

  # Server-Side Encryption
  sse_algorithm = {
    "my-secure-bucket" = "AES256"
  }

  # Bucket Policy (SSL Only)
  bucket_policies = {
    "my-secure-bucket" = jsonencode({
      Version = "2012-10-17"
      Statement = [
        {
          Sid       = "AllowSSLRequestsOnly"
          Effect    = "Deny"
          Principal = "*"
          Action    = "s3:*"
          Resource = [
            "arn:aws:s3:::my-secure-bucket",
            "arn:aws:s3:::my-secure-bucket/*"
          ]
          Condition = {
            Bool = { "aws:SecureTransport" = "false" }
          }
        }
      ]
    })
  }

  tags = {
    Environment = "production"
  }
}
```

### CORS 설정 예시

```hcl
module "s3" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-s3.git"

  bucket_names = ["my-static-bucket"]

  # Server-Side Encryption
  sse_algorithm = {
    "my-static-bucket" = "AES256"
  }

  # CORS Configuration
  cors_rules = {
    "my-static-bucket" = [
      {
        allowed_headers = ["*"]
        allowed_methods = ["GET", "PUT", "POST"]
        allowed_origins = ["https://example.com", "https://www.example.com"]
        expose_headers  = ["ETag", "x-amz-meta-custom-header"]
        max_age_seconds = 3600
      }
    ]
  }

  tags = {
    Environment = "production"
  }
}
```

### Access Logging 설정 예시

```hcl
module "s3" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-s3.git"

  bucket_names         = ["my-app-bucket", "my-logs-bucket"]
  bucket_force_destroy = [false, true]

  # Server-Side Encryption
  sse_algorithm = {
    "my-app-bucket"  = "AES256"
    "my-logs-bucket" = "AES256"
  }

  # Logging Configuration
  logging_target_bucket = {
    "my-app-bucket" = "my-logs-bucket"
  }
  logging_target_prefix = {
    "my-app-bucket" = "s3-access-logs/my-app-bucket/"
  }

  tags = {
    Environment = "production"
  }
}
```

### Object Lock 설정 예시

```hcl
module "s3" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-s3.git"

  bucket_names              = ["my-compliance-bucket"]
  bucket_object_lock_enabled = [true]

  # Versioning (Required for Object Lock)
  versioning_status = {
    "my-compliance-bucket" = "Enabled"
  }

  # Server-Side Encryption
  sse_algorithm = {
    "my-compliance-bucket" = "AES256"
  }

  # Object Lock Configuration
  object_lock_mode = {
    "my-compliance-bucket" = "COMPLIANCE"
  }
  object_lock_days = {
    "my-compliance-bucket" = 365
  }

  tags = {
    Environment = "production"
    Compliance  = "required"
  }
}
```

## Inputs

### S3 Buckets

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| bucket_names | S3 버킷 이름 목록 | `list(string)` | `[]` | no |
| bucket_force_destroy | 버킷별 force_destroy 설정 목록 | `list(bool)` | `[]` | no |
| bucket_object_lock_enabled | 버킷별 object_lock_enabled 설정 목록 | `list(bool)` | `[]` | no |
| bucket_tags | 버킷별 추가 태그 | `map(map(string))` | `{}` | no |

### S3 Bucket Versioning

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| versioning_status | 버킷별 버저닝 상태 (Enabled, Suspended, Disabled) | `map(string)` | `{}` | no |
| versioning_mfa_delete | 버킷별 MFA 삭제 설정 (Enabled, Disabled) | `map(string)` | `{}` | no |

### S3 Bucket Server-Side Encryption

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| sse_algorithm | 버킷별 SSE 알고리즘 (AES256, aws:kms, aws:kms:dsse) | `map(string)` | `{}` | no |
| sse_kms_master_key_id | 버킷별 KMS 키 ID | `map(string)` | `{}` | no |
| sse_bucket_key_enabled | 버킷별 버킷 키 활성화 여부 | `map(bool)` | `{}` | no |

### S3 Bucket Public Access Block

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| block_public_acls | 버킷별 퍼블릭 ACL 차단 설정 | `map(bool)` | `{}` | no |
| block_public_policy | 버킷별 퍼블릭 정책 차단 설정 | `map(bool)` | `{}` | no |
| ignore_public_acls | 버킷별 퍼블릭 ACL 무시 설정 | `map(bool)` | `{}` | no |
| restrict_public_buckets | 버킷별 퍼블릭 버킷 제한 설정 | `map(bool)` | `{}` | no |

### S3 Bucket Lifecycle Configuration

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| lifecycle_rules | 버킷별 라이프사이클 규칙 목록 | `map(list(object))` | `{}` | no |

### S3 Bucket Policy

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| bucket_policies | 버킷별 버킷 정책 (JSON 문자열) | `map(string)` | `{}` | no |

### S3 Bucket CORS Configuration

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cors_rules | 버킷별 CORS 규칙 목록 | `map(list(object))` | `{}` | no |

### S3 Bucket Logging

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| logging_target_bucket | 버킷별 로그 대상 버킷 | `map(string)` | `{}` | no |
| logging_target_prefix | 버킷별 로그 대상 접두사 | `map(string)` | `{}` | no |

### S3 Bucket Object Lock Configuration

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| object_lock_mode | 버킷별 Object Lock 모드 (GOVERNANCE, COMPLIANCE) | `map(string)` | `{}` | no |
| object_lock_days | 버킷별 Object Lock 보존 기간 (일) | `map(number)` | `{}` | no |
| object_lock_years | 버킷별 Object Lock 보존 기간 (년) | `map(number)` | `{}` | no |

### Common

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| tags | 모든 리소스에 적용할 태그 | `map(string)` | `{}` | no |

## Outputs

### S3 Buckets

| Name | Description |
|------|-------------|
| bucket_ids | 버킷 이름별 ID 맵 |
| bucket_arns | 버킷 이름별 ARN 맵 |
| bucket_domain_names | 버킷 이름별 도메인 이름 맵 |
| bucket_regional_domain_names | 버킷 이름별 리전 도메인 이름 맵 |
| bucket_hosted_zone_ids | 버킷 이름별 Route 53 Hosted Zone ID 맵 |
| bucket_regions | 버킷 이름별 AWS 리전 맵 |

### S3 Bucket Versioning

| Name | Description |
|------|-------------|
| bucket_versioning_ids | 버킷 이름별 버저닝 구성 ID 맵 |

### S3 Bucket Server-Side Encryption Configuration

| Name | Description |
|------|-------------|
| bucket_sse_ids | 버킷 이름별 SSE 구성 ID 맵 |

### S3 Bucket Public Access Block

| Name | Description |
|------|-------------|
| bucket_public_access_block_ids | 버킷 이름별 퍼블릭 액세스 블록 ID 맵 |

### S3 Bucket Lifecycle Configuration

| Name | Description |
|------|-------------|
| bucket_lifecycle_ids | 버킷 이름별 라이프사이클 구성 ID 맵 |

### S3 Bucket Policy

| Name | Description |
|------|-------------|
| bucket_policy_ids | 버킷 이름별 버킷 정책 ID 맵 |

### S3 Bucket CORS Configuration

| Name | Description |
|------|-------------|
| bucket_cors_ids | 버킷 이름별 CORS 구성 ID 맵 |

### S3 Bucket Logging

| Name | Description |
|------|-------------|
| bucket_logging_ids | 버킷 이름별 로깅 구성 ID 맵 |

### S3 Bucket Object Lock Configuration

| Name | Description |
|------|-------------|
| bucket_object_lock_ids | 버킷 이름별 Object Lock 구성 ID 맵 |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0.0 |
| aws | >= 5.0.0 |
