provider "aws" {
  region = "eu-west-2"

  default_tags {
    tags = {
      Environment = "shared"
      Project     = "CDEBite"
      ManagedBy   = "terraform"
      Owner       = "tim"
    }
  }
}

