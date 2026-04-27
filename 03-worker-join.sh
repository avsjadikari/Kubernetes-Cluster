#!/bin/bash
# Worker Node Join Script
# Run this on App Nodes: 10.10.10.110, 10.10.10.120, 10.10.10.130, 10.10.10.140, 10.10.10.150
# Replace <JOIN_COMMAND> with the actual command from control plane

set -e

echo "=== Joining Kubernetes Cluster ==="

# Paste the join command from control plane here
# Example: sudo kubeadm join 10.10.10.100:6443 --token <token> --discovery-token-ca-cert-hash sha256:<hash>

echo "Please run the join command provided by the control plane node"
echo "Example format:"
echo "  sudo kubeadm join 10.10.10.100:6443 --token <token> --discovery-token-ca-cert-hash sha256:<hash>"

# Uncomment and use the line below with your actual join command
# sudo kubeadm join <JOIN_COMMAND>

echo "=== Worker node join complete! ==="
