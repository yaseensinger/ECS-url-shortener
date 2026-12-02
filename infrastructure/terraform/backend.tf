terraform {
  backend "s3" {
    bucket       = "yaseen-url-shortener-terraform-state"
    key          = "terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true

  }
}