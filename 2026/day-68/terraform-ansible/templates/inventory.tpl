[all:vars]
ansible_python_interpreter=usr/bin/python3

[servers]
%{for name, inst in instances ~}
${name} ansible_host=${inst.public_ip} ansible_user=${inst.user}
%{ endfor ~}