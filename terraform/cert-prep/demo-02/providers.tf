terraform {
  cloud {
    organization = "ayobami-sm-org"
    hostname = "app.terraform.io"

    workspaces {
      project = "hcp-env-learning"

      tags = {
        layer = "learning"
        source = "hcp"
      }
    }
  }
}

provider "aws" {

  region = var.aws_region["east"]
}

provider "aws" {
  alias  = "west"
  region = var.aws_region["west"]
}