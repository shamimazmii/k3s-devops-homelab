.PHONY: tf-init tf-plan tf-apply ping cluster deploy-local pods test-lb

tf-init:
	cd terraform && terraform init

tf-plan:
	cd terraform && terraform plan

tf-apply:
	cd terraform && terraform apply

ping:
	cd ansible && ansible -i inventory.ini all -m ping

cluster:
	cd ansible && ansible-playbook -i inventory.ini playbook.yml

deploy-local:
	cd ansible && ansible-playbook -i inventory.ini deploy-app.yml

pods:
	kubectl --kubeconfig kubeconfig -n demo-app get pods -o wide

test-lb:
	./scripts/test-loadbalancing.sh $${NODE_IP:-192.168.1.31} $${HOSTNAME:-flask-demo.local}
