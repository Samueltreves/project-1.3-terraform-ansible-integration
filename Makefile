
.PHONY: help infra-up configure deploy test destroy

TF_DIR := terraform
ANSIBLE_DIR := ansible

help:
	@echo "Available commands:"
	@echo "  make infra-up   - Create AWS infrastructure with Terraform"
	@echo "  make configure  - Run Ansible playbook on the servers"
	@echo "  make deploy     - Run infra-up and then configure"
	@echo "  make test       - Validate Terraform and Ansible syntax"
	@echo "  make destroy    - Destroy all AWS infrastructure"

infra-up:
	cd $(TF_DIR) && terraform init && terraform apply -auto-approve

configure:
	cd $(ANSIBLE_DIR) && ansible-playbook playbooks/site.yml

deploy: infra-up configure

test:
	cd $(TF_DIR) && terraform validate
	cd $(ANSIBLE_DIR) && ansible-playbook playbooks/site.yml --syntax-check

destroy:
	cd $(TF_DIR) && terraform destroy -auto-approve

test:
	cd $(TF_DIR) && terraform validate
	cd $(ANSIBLE_DIR) && ansible-playbook playbooks/site.yml --syntax-check


destroy:
	cd $(TF_DIR) && terraform destroy -auto-approve
