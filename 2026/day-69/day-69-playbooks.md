# Day 69 -- Ansible Playbooks and Modules


### What is an Ansible Playbook?
An Ansible Playbook is a YAML file that contains a set of instructions describing what tasks Ansible should execute on managed nodes.

It defines:
- What tasks need to be performed.
- Which managed nodes should execute those tasks.
- What privileges are required.
- Which Ansible modules should be used.


## Task 1: Our First Playbook
Create install-nginx.yml:
```bash
---
- name: Install and start Nginx on web servers
  hosts: web
  become: true

  tasks:
    - name: Install Nginx
      yum:
        name: nginx
        state: present

    - name: Start and enable Nginx
      service:
        name: nginx
        state: started
        enabled: true

    - name: Create a custom index page
      copy:
        content: "<h1>Deployed by Ansible - TerraWeek Server</h1>"
        dest: /usr/share/nginx/html/index.html
```

## Task 2: Understand the Playbook Structure

Open our playbook and annotate each part in your notes:
```bash
---                                    # YAML document start
- name: Play name                      # PLAY -- targets a group of hosts
  hosts: web                           # Which inventory group to run on
  become: true                         # Run tasks as root (sudo)

  tasks:                               # List of TASKS in this play
    - name: Task name                  # TASK -- one unit of work
      module_name:                     # MODULE -- what Ansible does
        key: value                     # Module arguments
```
Playbook → Plays → Tasks → Modules

Hierarchy:
- Playbook: The complete YAML automation file.
- Play: Defines the target hosts and the tasks to execute.
- Task: Represents an individual operation.
- Module: Performs the actual operation on managed nodes.

4. Understanding Each Component
```
Component	                    Description

`---`	                    Indicates the beginning of a YAML document.
- name`	                    Provides a descriptive name for a play or task.
`hosts`	                    Specifies the inventory group or managed nodes where the play will execute.
`become`	                Enables privilege escalation, usually using sudo.
`tasks`	                    Contains a list of operations to perform.
`ansible.builtin.package`	Module used to manage software packages.
`ansible.builtin.service`	Module used to manage system services.
`name`	                    Specifies the package or service name within the module.
`state`	                    Defines the desired state of a resource.
`enabled`	                Ensures a service starts automatically at boot when set to yes.
```

### Q. What is the difference between a play and a task?
Play:
- A Play defines which managed hosts Ansible should target and what group of tasks should be executed on them.
- It contains configurations such as hosts, become, vars, and tasks.
- A playbook can contain multiple plays targeting different inventory groups.

Task:
- A Task represents an individual operation that Ansible needs to perform on managed nodes.
- It is defined inside the tasks section of a play.
- Each task generally uses an Ansible module to perform a specific operation.

### Q. Can you have multiple plays in one playbook?
Yes. An Ansible Playbook can contain multiple plays, and each play can target different inventory groups and perform different sets of tasks.

### Q. What does `become: true` do at the play level vs the task level?
`become: true` enables privilege escalation in Ansible. It allows Ansible to execute tasks with elevated permissions, usually as the root user using sudo.

1. Play-level `become: true`

When we define `become: true` at the play level, privilege escalation is applied to all tasks within that play by default.

2. Task-level `become: true`

When we define `become: true` inside an individual task, privilege escalation applies only to that particular task.

### Q. What happens if a task fails -- do remaining tasks still run?
No, not by default. If a task fails on a managed node, Ansible stops executing the remaining tasks for that particular host.

However, Ansible continues executing tasks on other managed hosts that have not failed.

## Task 3: Learn the Essential Modules

Practice each of these modules by writing a playbook called essential-modules.yml with multiple tasks:

1) yum/apt -- Install and remove packages:

```yml
- name: Install multiple packages
  yum:
    name:
      - git
      - curl
      - wget
      - tree
    state: present
```

2) service -- Manage services:
```yml
- name: Ensure Nginx is running
  service:
    name: nginx
    state: started
    enabled: true
```
3) copy -- Copy files from control node to managed nodes:
```yml
- name: Copy config file
  copy:
    src: files/app.conf
    dest: /etc/app.conf
    owner: root
    group: root
    mode: '0644'
```
4) file -- Create directories and manage permissions:
```yml
- name: Create application directory
  file:
    path: /opt/myapp
    state: directory
    owner: ec2-user
    mode: '0755'
```
5) command -- Run a command (no shell features):
```yml
- name: Check disk space
  command: df -h
  register: disk_output

- name: Print disk space
  debug:
    var: disk_output.stdout_lines
```

6) shell -- Run a command with shell features (pipes, redirects):
```yml
- name: Count running processes
  shell: ps aux | wc -l
  register: process_count

- name: Show process count
  debug:
    msg: "Total processes: {{ process_count.stdout }}"
```

7) lineinfile -- Add or modify a single line in a file:
```yml
- name: Set timezone in environment
  lineinfile:
    path: /etc/environment
    line: 'TZ=Asia/Kolkata'
    create: true
```

Create a files/ directory with a sample app.conf file for the copy task. Run the playbook against all servers.

![](images/essential-modules.png)

### Q. What is the difference between command and shell? When should you use each?
1. command module:
- Executes commands directly without using a shell.
- Does not support shell features such as pipes (|), redirection (>), or variable expansion.
- Use it for simple commands that do not require shell-specific features.

2. shell module:
- Executes commands through the remote system's shell (usually /bin/sh).
- Supports shell features such as pipes (|), redirection (>), variables, and command chaining (&&).
- Use it when commands require shell-specific functionality.

## Task 4: Handlers -- Restart Services Only When Needed

Handlers are tasks that run only when triggered by a notify. This avoids unnecessary service restarts.

Create nginx-config.yml:
```yml
---
- name: Configure Nginx with a custom config
  hosts: web
  become: true

  tasks:
    - name: Install Nginx
      yum:
        name: nginx
        state: present

    - name: Deploy Nginx config
      copy:
        src: files/nginx.conf
        dest: /etc/nginx/nginx.conf
        owner: root
        mode: '0644'
      notify: Restart Nginx

    - name: Deploy custom index page
      copy:
        content: "<h1>Managed by Ansible</h1><p>Server: {{ inventory_hostname }}</p>"
        dest: /usr/share/nginx/html/index.html

    - name: Ensure Nginx is running
      service:
        name: nginx
        state: started
        enabled: true

  handlers:
    - name: Restart Nginx
      service:
        name: nginx
        state: restarted
```

Create `files/nginx.conf` with a basic Nginx config.
```
user www-data;
worker_processes auto;
pid /run/nginx.pid;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    sendfile on;
    keepalive_timeout 65;

    server {
        listen 80;
        server_name _;

        root /usr/share/nginx/html;
        index index.html;

        location / {
            try_files $uri $uri/ =404;
        }
    }
}

```

Run the playbook:

First run: handler triggers because the config file is new
Second run: handler does NOT trigger because nothing changed

![](images/handler-ex.png)

## Task 5: Dry Run, Diff, and Verbosity

Before running playbooks on production, always preview changes first.

1. Dry run (check mode) -- shows what would change without changing anything:

`ansible-playbook install-nginx.yml --check`

2. Diff mode -- shows the actual file differences:

`ansible-playbook nginx-config.yml --check --diff`

3. Verbosity -- increase output detail for debugging:

`ansible-playbook install-nginx.yml -v       # verbose`
`ansible-playbook install-nginx.yml -vv      # more verbose`
`ansible-playbook install-nginx.yml -vvv     # connection debugging`

4. Limit to specific hosts:

`ansible-playbook install-nginx.yml --limit web-server`

5. List what would be affected without running:

`ansible-playbook install-nginx.yml --list-hosts`
`ansible-playbook install-nginx.yml --list-tasks`