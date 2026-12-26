# --------------------------------------------------
# Project 7 - Remote State Configuration
# --------------------------------------------------

terraform {
  backend "s3" {
    key          = "project7/bootstrap/terraform.tfstate"
    region       = "ap-southeast-1"
    encrypt      = true
    use_lockfile = true
  }
}
