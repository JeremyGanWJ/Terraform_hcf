# HCL exercise: one example of each kind of top-level block.
# Practice only: `plan` and `apply` contact AWS. The data block reads an
# existing bucket; the exercise's "not-managed-by-us" doesn't exist.

# 1. terraform block: which providers this project needs, and from where.
terraform {
  required_version = "~> 1.7"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0" # 6.x reads the `aws login` session; 5.x can't
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# provider: settings for one provider (region here; credentials come from
# the default AWS profile).
provider "aws" {
  region = "ap-southeast-2"
}

# 2. resource: something Terraform creates, changes and destroys.
resource "aws_s3_bucket" "my_bucket" {
  bucket = var.bucket_name
}

# 3. data: something read from outside this project; never changed by it.
data "aws_s3_bucket" "my_external_bucket" {
  bucket = "amzn-demo-s3-bucket-bronze" # exists in the account; Terraform only reads it
}

output "external_bucket_region" {
  value = data.aws_s3_bucket.my_external_bucket.bucket_region
}

# 4. variable: an input, settable with -var, a .tfvars file or TF_VAR_bucket_name.
variable "bucket_name" {
  type        = string
  description = "My variable used to set bucket name"
  # The exercise uses "my_default_bucket_name", but S3 bucket names can't
  # contain underscores and must be unique across all of AWS.
  default = "my-default-bucket-name"
}

# 5. output: a value printed after apply and readable by other tools.
output "bucket_id" {
  value = aws_s3_bucket.my_bucket.id
}

# 6. locals: a named value used only inside this project (local.local_example).
locals {
  local_example = "This is a local variable"
}

# 7. module: another folder of .tf files, used as one reusable unit.
module "my_module" {
  source = "./module-example"
}
