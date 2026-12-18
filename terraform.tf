terraform {

  cloud {
    organization = "centience"
    workspace {
      project = "Learn terraform"
      name = "learn-terraform-asw-get-started"
    }
  }
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }
  }

  required_version = ">= 1.2"
}
