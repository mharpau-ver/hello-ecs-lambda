terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  default = "us-east-1"
}

variable "your_name" {
  default = "mm"
}

variable "domain_name" {
  default = "backend.exemple.com"
}

variable "full_domain" {
  default = "dev.mm.backend.exemple.com"
}
