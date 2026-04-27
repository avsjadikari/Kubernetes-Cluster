# Kubernetes Cluster Setup Guide

## Cluster Architecture

| Node Type     | Hostname      | IP Address    | Role                    |
|---------------|---------------|---------------|-------------------------|
| Control Plane | k8s-control   | 10.10.10.100  | Master node             |
| App Node 1    | k8s-app-1     | 10.10.10.110  | Worker node             |
| App Node 2    | k8s-app-2     | 10.10.10.120  | Worker node             |
| App Node 3    | k8s-app-3     | 10.10.10.130  | Worker node             |
| App Node 4    | k8s-app-4     | 10.10.10.140  | Worker node             |
| App Node 5    | k8s-app-5     | 10.10.10.150  | Worker node             |
| DB Node       | k8s-db-1      | 10.10.10.160  | PostgreSQL 18 (External)|

## Prerequisites

- 7 VMs with Ubuntu 24.04 LTS
- Minimum 2GB RAM per node (4GB+ recommended for control plane)
- 2+ CPU cores per node
- Network connectivity between all nodes
- SSH access to all nodes
- Static IP addresses configured

## Setup Steps

### Step 1: Run Prerequisites on ALL Nodes (10.10.10.100 - 10.10.10.160)

SSH into each node and run:

```bash
# Copy the script to all nodes
scp 01-prerequisites.sh user@10.10.10.XX:~/

# Run on each node
bash 01-prerequisites.sh
```

This will:
- Disable swap
- Load required kernel modules
- Install containerd
- Install kubelet, kubeadm, kubectl

### Step 2: Initialize Control Plane (10.10.10.100 ONLY)

```bash
# Copy and run on control plane
scp 02-control-plane-setup.sh user@10.10.10.100:~/
ssh user@10.10.10.100
bash 02-control-plane-setup.sh
```

**IMPORTANT:** Save the join command output from this step!

### Step 3: Join Worker Nodes (10.10.10.110 - 10.10.10.150)

On EACH app node, run the join command from Step 2:

```bash
# Example (use your actual command):
sudo kubeadm join 10.10.10.100:6443 --token <token> --discovery-token-ca-cert-hash sha256:<hash>
```

### Step 4: Verify Cluster (From Control Plane)

```bash
# Copy and run verification
scp 05-verify-cluster.sh user@10.10.10.100:~/
ssh user@10.10.10.100
bash 05-verify-cluster.sh
```

Expected output: All 6 nodes (1 control + 5 workers) should show `Ready` status

### Step 5: Setup PostgreSQL DB Node (10.10.10.160 ONLY)

```bash
# Copy and run on DB node
scp 04-db-node-setup.sh user@10.10.10.160:~/
ssh user@10.10.10.160
bash 04-db-node-setup.sh
```

### Step 6: Setup Kubernetes Dashboard (10.10.10.100 ONLY)

```bash
# Copy and run on control plane
scp 06-dashboard-setup.sh user@10.10.10.100:~/
ssh user@10.10.10.100
bash 06-dashboard-setup.sh
```

**Access Dashboard:**

```bash
# Get admin token
kubectl -n kubernetes-dashboard create token admin-user

# Start proxy (keep running)
kubectl proxy

# Open in browser
http://localhost:8001/api/v1/namespaces/kubernetes-dashboard/services/https:kubernetes-dashboard:/proxy/
```

**Alternative: NodePort Access (for external access)**

```bash
kubectl patch svc kubernetes-dashboard -n kubernetes-dashboard -p '{"spec": {"type": "NodePort"}}'
# Then access via: https://10.10.10.100:30000
```

## Post-Installation

### Access Cluster from Control Plane

```bash
# Configure kubectl
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

# Check nodes
kubectl get nodes

# Check pods
kubectl get pods --all-namespaces
```

### Deploy Sample Application

```bash
kubectl create deployment nginx --image=nginx
kubectl expose deployment nginx --port=80 --type=NodePort
kubectl get services
```

### Connect Applications to PostgreSQL

Create a Kubernetes Secret for DB credentials:

```bash
kubectl create secret generic postgres-secret \
  --from-literal=host=10.10.10.160 \
  --from-literal=port=5432 \
  --from-literal=username=postgres \
  --from-literal=password=your-secure-password
```

## Troubleshooting

### Check node status
```bash
kubectl describe nodes
```

### Check pod logs
```bash
kubectl logs <pod-name> -n <namespace>
```

### Reset and rejoin a worker node
```bash
# On worker node
sudo kubeadm reset -f

# Then rejoin with the kubeadm join command
```

### Check containerd status
```bash
sudo systemctl status containerd
```

## Network Configuration

- **Pod Network CIDR:** 192.168.0.0/16 (Calico)
- **Service CIDR:** 10.96.0.0/12 (default)
- **CNI Plugin:** Calico v3.28.0

## Security Notes

1. Change default PostgreSQL password immediately
2. Configure firewall rules (UFW) to allow only necessary traffic
3. Enable automatic security updates
4. Use RBAC for cluster access control
5. Consider implementing network policies

## Useful Commands

```bash
# View all resources
kubectl get all --all-namespaces

# Scale deployment
kubectl scale deployment <name> --replicas=3

# View cluster events
kubectl get events --all-namespaces

# Check component status
kubectl get componentstatuses

# Drain node for maintenance
kubectl drain <node-name> --ignore-daemonsets

# Uncordon node
kubectl uncordon <node-name>
```
