variable "instances" {
  type = map(object({
    ami           = string
    user          = string
    os_family     = string
    instance_type = string
  }))

  default = {
    "control-node" = {
      ami           = "ami-02f853b31ccb5871f"
      user          = "ubuntu"
      os_family     = "ubuntu"
      instance_type = "t3.small"
    }
    "app-server" = {
      ami           = "ami-02f853b31ccb5871f"
      user          = "ubuntu"
      os_family     = "ubuntu"
      instance_type = "t3.micro"
    }
    "db-server" = {
      ami           = "ami-0593d733c2fc5bd2e"
      user          = "ec2-user"
      os_family     = "Amazon linux"
      instance_type = "t3.micro"
    }
    "web-server" = {
      ami           = "ami-0866e0e2b09f899d8"
      user          = "ec2-user"
      os_family     = "RHEl"
      instance_type = "t3.micro"
    }
  }
}