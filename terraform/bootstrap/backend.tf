terraform {
    backend "s3" {
        bucket = "cdebite-tf-state-981708386531"
        key="bootstrap/terraform.tfstate"
        region =   "eu-west-2"
        use_lockfile= true
        encrypt = true
      
         }
}

