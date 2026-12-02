output "public_ip" {
  value = {
    for name, instance in aws_instance.demo_inst : name => {
      public_ip = instance.public_ip
      user      = var.instances[name].user
      os_family = var.instances[name].os_family
    }
  }
}
