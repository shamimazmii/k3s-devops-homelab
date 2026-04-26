# k3s DevOps Homelab on Proxmox

End-to-end portfolio project untuk showcase kemahiran DevOps/SRE:

- Proxmox VM provisioning menggunakan Terraform
- k3s cluster installation menggunakan Ansible
- Flask dummy app containerized dengan Docker
- Kubernetes Deployment, Service, dan Traefik Ingress
- GitHub Actions CI/CD dengan GHCR dan self-hosted runner
- Demo load balancing melalui hostname Pod yang berubah bila refresh/curl berulang kali

## Architecture

```text
GitHub Actions
 ├── build image -> GHCR
 └── deploy via self-hosted runner

Proxmox
 ├── k3s-cp-01      192.168.1.31
 └── k3s-worker-01  192.168.1.32

k3s
 ├── Traefik Ingress
 ├── Service: flask-app
 └── Deployment: flask-app, 3 replicas
```

## Prerequisites

Workstation/laptop:

- Git
- SSH key
- Terraform
- Ansible
- kubectl
- optional: GitHub CLI `gh`

Proxmox:

- Proxmox VE host with API access
- VM bridge, usually `vmbr0`
- datastore for ISO/cloud image, usually `local`
- datastore for VM disk, usually `local-lvm`
- static IP range available for k3s nodes

GitHub:

- GitHub repo
- GitHub Actions enabled
- GHCR package permission enabled through workflow `packages: write`
- self-hosted runner with labels: `self-hosted`, `homelab`, `k3s`

## 1. Install workstation tools

Ubuntu/Debian workstation:

```bash
./scripts/install-workstation-tools-ubuntu.sh
```

Or install manually:

```bash
sudo apt update
sudo apt install -y git curl unzip python3 python3-pip python3-venv openssh-client jq
```

Generate SSH key if you do not have one:

```bash
ssh-keygen -t ed25519 -C "homelab-k3s"
```

## 2. Prepare Proxmox API token

Fast homelab path:

1. Proxmox UI
2. Datacenter > Permissions > API Tokens
3. Add token for your admin user, for example `root@pam!terraform`
4. For a private lab, disable privilege separation for first test
5. Copy token secret immediately

Recommended later: create a least-privilege Terraform user/role instead of using root token.

## 3. Configure Terraform variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars
```

Edit these values:

```hcl
proxmox_api_url   = "https://YOUR_PROXMOX_IP:8006/api2/json"
proxmox_api_token = "USER@REALM!TOKENID=SECRET"
proxmox_node_name = "pve"
gateway           = "192.168.1.1"
```

Also adjust VM IPs:

```hcl
k3s_nodes = {
  cp1 = {
    vm_id  = 301
    name   = "k3s-cp-01"
    ip     = "192.168.1.31"
    role   = "server"
    cores  = 2
    memory = 2048
    disk   = 32
  }
  worker1 = {
    vm_id  = 302
    name   = "k3s-worker-01"
    ip     = "192.168.1.32"
    role   = "agent"
    cores  = 2
    memory = 2048
    disk   = 32
  }
}
```

## 4. Provision VMs with Terraform

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

Terraform will also generate:

```text
ansible/inventory.ini
```

Test SSH access:

```bash
cd ../ansible
ansible -i inventory.ini all -m ping
```

## 5. Install k3s with Ansible

```bash
cd ansible
ansible-playbook -i inventory.ini playbook.yml
```

This will:

- prepare OS dependencies
- disable swap
- configure kernel/sysctl basics
- install k3s server on control-plane
- install k3s agent on worker
- fetch kubeconfig to repo root as `./kubeconfig`

Check cluster:

```bash
cd ..
export KUBECONFIG=$PWD/kubeconfig
kubectl get nodes -o wide
kubectl get pods -A
```

## 6. Push repo to GitHub

Using GitHub CLI:

```bash
cd k3s-devops-homelab
gh auth login
./scripts/create-github-repo.sh k3s-devops-homelab public
```

Manual method:

```bash
git init
git add .
git commit -m "Initial k3s DevOps homelab"
git branch -M main
git remote add origin git@github.com:YOUR_USERNAME/k3s-devops-homelab.git
git push -u origin main
```

## 7. Configure GitHub Actions self-hosted runner

Your deploy job targets this label set:

```yaml
runs-on: [self-hosted, homelab, k3s]
```

Make sure your existing runner has labels:

- `homelab`
- `k3s`

Runner options:

### Option A: runner is on k3s control-plane node

No kubeconfig secret is needed if the runner user can read a working kubeconfig at:

```text
~/.kube/config
```

Copy kubeconfig:

```bash
mkdir -p ~/.kube
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown $USER:$USER ~/.kube/config
sed -i "s/127.0.0.1/$(hostname -I | awk '{print $1}')/g" ~/.kube/config
```

### Option B: runner is another machine in same LAN

Add kubeconfig as GitHub secret:

```bash
base64 -w0 kubeconfig
```

Create repo secret:

```text
Settings > Secrets and variables > Actions > New repository secret
Name: KUBECONFIG_B64
Value: output from base64 command
```

Install kubectl on runner:

```bash
./scripts/runner-prereqs-ubuntu.sh
```

## 8. Deploy app through pipeline

Push to main:

```bash
git add .
git commit -m "Deploy Flask demo to k3s"
git push
```

GitHub Actions will:

1. Build Docker image from `app/`
2. Push image to GHCR
3. Deploy Kubernetes manifests to k3s through your self-hosted runner
4. Wait for rollout

## 9. Configure local DNS / hosts file

Default Ingress host:

```text
flask-demo.local
```

On your laptop/workstation:

```bash
sudo nano /etc/hosts
```

Add either control-plane IP or worker IP:

```text
192.168.1.31 flask-demo.local
```

Then open:

```text
http://flask-demo.local
```

## 10. Prove load balancing

Browser method:

- open `http://flask-demo.local`
- refresh several times
- watch Pod hostname change

CLI method:

```bash
./scripts/test-loadbalancing.sh 192.168.1.31 flask-demo.local
```

Expected output example:

```text
  7 flask-app-abc123-a1b2c
  6 flask-app-abc123-d3e4f
  7 flask-app-abc123-g5h6i
```

Scale manually:

```bash
kubectl --kubeconfig kubeconfig -n demo-app scale deployment flask-app --replicas=5
kubectl --kubeconfig kubeconfig -n demo-app rollout status deployment/flask-app
```

## Troubleshooting

### Ansible cannot SSH

Check:

```bash
ssh ubuntu@192.168.1.31
ssh ubuntu@192.168.1.32
```

If SSH key is wrong, fix `ssh_public_key_path` in Terraform and re-apply.

### k3s worker does not join

On worker:

```bash
sudo journalctl -u k3s-agent -f
```

On control-plane:

```bash
sudo cat /var/lib/rancher/k3s/server/node-token
kubectl get nodes -o wide
```

### Ingress not reachable

Check Traefik:

```bash
kubectl -n kube-system get pods | grep traefik
kubectl -n kube-system get svc traefik
kubectl -n demo-app get ingress
```

Check ports 80/443 are not blocked by firewall.

### GHCR image pull error

For public portfolio repo, set the GHCR package visibility to public.

For private packages, create a Kubernetes image pull secret and reference it in the Deployment.

### Terraform provider error

Run:

```bash
terraform init -upgrade
terraform validate
```

Then check Proxmox API token permission and datastore names.

## CV bullet

Built an automated k3s homelab on Proxmox using Terraform and Ansible, deploying a containerized Flask application with GitHub Actions CI/CD, GHCR, Traefik Ingress, multi-replica scaling, and load-balancing validation through Pod hostname rotation.
