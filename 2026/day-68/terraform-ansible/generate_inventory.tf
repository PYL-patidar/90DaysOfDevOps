resource "local_file" "dynamic_inventory" {

  filename = "${path.module}/inventory.ini"
  content = templatefile("${path.module}/templates/inventory.tpl",
    {
      instances = {
        for name, instance in aws_instance.demo_inst : name => {
          public_ip = instance.public_ip
          user      = var.instances[name].user
          os_family = var.instances[name].os_family
        }
      }
  })
  file_permission = "0644"
}