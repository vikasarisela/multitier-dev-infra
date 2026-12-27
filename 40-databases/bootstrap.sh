#!/bin/bash
set -e

COMPONENT="$1"

if [ -z "$COMPONENT" ]; then
  echo "Usage....................../////////////: $0 <component>"
  echo "1111111111111111111111":$1"
  exit 1
fi

sudo dnf install -y git ansible

export ANSIBLE_LOG_PATH=/var/log/ansible.log
sudo -E ansible-pull \
  -d /opt/roboshop/ansible/repo \
  -U "https://github.com/vikasarisela/ansible-roles-multitier.git" \
  -i inventory.ini \
  main.yaml \
  -e "component=$COMPONENT"


# sudo -E ansible-pull -d /opt/roboshop/ansible/repo -U "https://github.com/vikasarisela/ansible-roles-multitier.git" -i inventory.ini main.yaml -e "'component=$COMPONENT'"
# • sudo -E:
# 	• sudo runs ansible-pull as the root user so it has permission to create folders under /opt, install packages, and restart services.
# 	• -E (--preserve-env) tells sudo to keep the environment variables you exported right before it (specifically ANSIBLE_LOG_PATH=/var/log/ansible.log), which sudo would otherwise strip out for security.
# • ansible-pull:
# 	• Ansible's pull-mode CLI tool that fetches code from Git and runs it locally on the server.
# • \ (Backslashes):
# 	• Bash line-continuation characters—they simply split one long command across multiple lines so it is easier to read.
# • -d /opt/roboshop/ansible/repo:
# 	• Sets the destination directory on the RHEL server where Git clones your repository (instead of the default /root/.ansible/pull/...).
# • -U "https://github.com":
# 	• The Git repository URL to clone or pull updates from.
# • -i inventory.ini:
# 	• Points Ansible to your repo's inventory.ini file so it finds groups like [mongodb] and loads any matching group_vars/.
# • main.yaml:
# 	• The root playbook file inside your repository that Ansible executes.
# • -e "component='$COMPONENT'":
# 	• Passes an extra variable (component=mongodb) into main.yaml so hosts: "{{ component }}" and roles: ["{{ component }}"] target only that microservice.