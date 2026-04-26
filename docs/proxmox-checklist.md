# Proxmox Checklist

## Network

- Confirm bridge name: `vmbr0`
- Reserve IPs for k3s nodes
- Confirm gateway and DNS
- Make sure workstation can reach VM subnet

## Storage

- ISO/cloud image datastore: usually `local`
- VM disk datastore: usually `local-lvm`

## API Token

Example format:

```text
terraform@pve!homelab=TOKEN_SECRET
```

For first test in private homelab, root token with privilege separation disabled is the quickest path.
For long-term use, create a least-privilege role.

## VM Size

Minimum for this project:

- control-plane: 2 vCPU, 2 GB RAM, 32 GB disk
- worker: 2 vCPU, 2 GB RAM, 32 GB disk

Better if available:

- control-plane: 2 vCPU, 4 GB RAM
- worker: 2-4 vCPU, 4 GB RAM
