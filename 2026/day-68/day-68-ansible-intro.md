# Day 68 -- Introduction to Ansible and Inventory Setup

## Task 1: Understand Ansible

## What is Configuration Management? Why do we need it?

Configuration Management is the process of configuring and managing the provisioned infrastructure according to our requirements.

As we know, Terraform helps us build or provision infrastructure, such as EC2 instances, VPCs, subnets, and security groups.

But after creating the infrastructure, we need to make it ready to use. For that, we perform tasks like:
- Installing required software (Docker, Nginx, etc.).
- Configuring servers.
- Managing users and permissions.
- Starting and managing services.
- Deploying applications.
- Maintaining consistent configurations across multiple servers.

Performing all these tasks manually on each individual server takes a lot of time and effort. We also have to repeat the same tasks on every machine.
As the number of servers increases, managing and configuring them manually becomes even more difficult.

why don't we automate them?
This is where Ansible comes into the picture.

Ansible is an automation and configuration management tool that helps us automate repetitive configuration tasks across multiple servers. It saves time, reduces human errors, and maintains consistency across our infrastructure.

## How is Ansible different from Chef, Puppet, and Salt?
Chef, Puppet, Salt, and Ansible are all configuration management and automation tools. They help automate server configuration, software installation, and infrastructure management.
However, they differ in their architecture and communication mechanisms.

1. Ansible
- Agentless: Ansible does not require a dedicated agent to be installed on managed Linux servers.
- Push-based: The Control Node pushes configuration instructions to managed nodes.
- SSH-based: It primarily uses SSH to communicate with Linux servers.
- Idempotency: Ansible modules are generally designed to ensure that repeated execution maintains the desired state without making unnecessary changes.

2. Chef, Puppet, and Salt
These tools traditionally use an agent-based architecture, although their architectures and operating modes differ.
- Agent-based: Managed nodes generally run an agent that communicates with a central server or controller.
- Pull-based: In traditional pull-based configurations, agents periodically contact the central server to retrieve configuration instructions and apply them.
- Continuous management: Agents can regularly check and maintain the desired configuration.

## What does "agentless" mean? How does Ansible connect to managed nodes?
Agentless means no dedicated agent installation is required on managed nodes. Ansible uses SSH to communicate with Linux servers and automate their configuration.

## Draw or describe the Ansible architecture:

![](images/ansible-architecture.jpg)

Main Components of Ansible Architecture

1. Control Node: The machine where Ansible is installed and from where we execute automation tasks.

2. Managed Nodes: These are the remote servers that Ansible manages and configures.

3. Inventory
Inventory is a file that contains the list of managed nodes (servers) that Ansible needs to connect to.

It can contain:
- IP addresses or hostnames.
- Server groups.
- Connection-related information.

4. Playbooks

Playbooks are YAML files that define what tasks Ansible should perform and on which managed nodes.

For example:
- Install Docker.
- Configure Nginx.
- Create users.
- Start services.

5. Modules

Modules are small units of work that Ansible executes on managed nodes to perform specific tasks.

Examples:
- apt – Install packages on Debian/Ubuntu.
- copy – Copy files to remote servers.
- service – Manage services.
- user – Manage users.

In short:

The Control Node uses Inventory to identify Managed Nodes, reads Playbooks to understand what needs to be done, and executes the required Modules on those nodes through SSH.

## Task 2 : Set Up My Lab Environment

We need 2-3 EC2 instances to practice on.

Use Terraform to provision 3 EC2 instances with:
    - Amazon Linux 2 or Ubuntu 22.04
    - t3.micro instance type
    - A security group allowing SSH (port 22 and 80)
    - A key pair for SSH access

Verify you can SSH into each one from your control node:
```
ssh -i ~/your-key.pem ec2-user@<public-ip-1>
ssh -i ~/your-key.pem ec2-user@<public-ip-2>
ssh -i ~/your-key.pem ec2-user@<public-ip-3>
```

## Task 3: Install Ansible
Install Ansible on our control node:
```
# Ubuntu/Debian
sudo apt update
sudo apt install ansible -y
```

### Q. On which machine did you install Ansible? Why is it only needed on the control node?
I installed Ansible on the control node, which is my Ubuntu EC2 instance.
Ansible follows an agentless architecture, so it does not require installation on every managed node.

The control node is responsible for running Ansible playbooks and managing the target machines. It connects to managed nodes through SSH and executes the required tasks remotely.

## Task 4: Create Your Inventory File
The inventory tells Ansible which servers to manage. Create a project directory and your first inventory:
```bash
mkdir ansible-practice && cd ansible-practice 
```

Create a file called inventory.ini:
```ini
[web]
web-server ansible_host=<PUBLIC_IP_1>
web-server ansible_user=ec2-user

[app]
app-server ansible_host=<PUBLIC_IP_2>
app-server ansible_user=ec2-user

[db]
db-server ansible_host=<PUBLIC_IP_3>
db-server ansible_user=ec2-user

[all:vars]
ansible_ssh_private_key_file=~/your-key.pem
ansible_host_key_checking=False
ansible_python_interpreter=/usr/bin/pyhton3
```

Verify Ansible can reach all hosts:
```bash
ansible all -i inventory.ini -m ping
```

we can see green SUCCESS with "ping": "pong" for each host.
![](images/inventory-ping-output.png)

Troubleshoot If ping fails:
    - Check the SSH key path and permissions (chmod 400 your-key.pem)
    - Check the security group allows SSH from your IP
    - Check the ansible_user matches your AMI (ec2-user for Amazon Linux, ubuntu for Ubuntu)
    - Disable host key checking `host_key_checking=False` 

## Task 5: Run Ad-Hoc Commands
Ad-hoc commands let you run quick one-off tasks without writing a playbook.
1. Check uptime on all servers:
```bash
ansible all -i inventory.ini -m command -a "uptime"
```
![](images/adhoc-uptime.png)

2. Check free memory on web servers only:
```bash
ansible web -i inventory.ini -m command -a "free -h"
```
![](images/adhoc-free.png)

3. Check disk space on all servers:
```bash
ansible all -i inventory.ini -m command -a "df -h"
```
![](images/adhoc-df.png)

4. Install a package on the web group:
```bash
ansible web -i inventory.ini -m yum -a "name=git state=present" --become
```
![](images/adhoc-pkg-install.png)

5. Copy a file to all servers:
```bash
ansible all -i inventory.ini -m copy -a "src=/home/ubuntu/hello.txt dest=/tmp/hello.txt"
```
6. Verify the file was copied:
```bash
ansible all -i inventory.ini -m command -a "cat /tmp/hello.txt"
```
![](images/copy-file.png)

### Q. What does --become do? When do you need it?
--become is used for privilege escalation in Ansible. It allows Ansible to execute tasks with elevated permissions, usually as root. We use it when performing administrative operations such as installing packages, managing services, and modifying system configuration files on managed nodes.

## Task 6: Explore Inventory Groups and Patterns

### Q. What is a group of groups in Ansible?

A group of groups is a parent group that contains multiple child groups. We use :children in the inventory file to define this relationship. It helps organize managed nodes based on their categories and allows us to execute tasks across multiple groups using a single parent group.

Remember: :children = Group of groups.

1. Create a group of groups -- add this to your inventory.ini:
```ini
[application:children]
web
app

[all_servers:children]
application
db
```

2. Run commands against different groups:

```bash
ansible application -i inventory.ini -m ping     # web + app servers
ansible db -i inventory.ini -m ping               # only db server
ansible all_servers -i inventory.ini -m ping      # everything
```
3. Use patterns:
```bash
ansible 'web:app' -i inventory.ini -m ping        # OR: web or app
ansible 'all:!db' -i inventory.ini -m ping        # NOT: all except db
```
![](images/group_of_groups.png)
![](images/group_of_groups2.png)

4. Create an 'ansible.cfg' to avoid typing -i inventory.ini every time:
```bash
[defaults]
inventory = inventory.ini
host_key_checking = False
remote_user = ec2-user
private_key_file = ~/your-key.pem
```

5. Now you can simply run:
```bash
ansible all -m ping
```

Verify: Does ansible all -m ping work without specifying the inventory file?
![](images/without_pass_inventory.png)