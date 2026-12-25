terraform {
  backend "s3" {
    bucket       = "lab15-terraform-state-517973842523-tehreem"
    key          = "terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
