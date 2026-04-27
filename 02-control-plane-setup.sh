#!/bin/bash
# Control Plane Node Setup
# Run this on 10.10.10.100 ONLY

set -e

echo "=== Initializing Kubernetes Control Plane ==="

# Define pod network CIDR (Calico)
POD_NETWORK_CIDR="192.168.0.0/16"

# Initialize the cluster
sudo kubeadm init --pod-network-cidr=$POD_NETWORK_CIDR --apiserver-advertise-address=10.10.10.100

# Setup kubeconfig for current user
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

# Install Calico CNI
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.28.0/manifests/tigera-operator.yaml
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.28.0/manifests/custom-resources.yaml

# Wait for Calico pods to be ready
echo "Waiting for Calico pods to be ready..."
kubectl wait --for=condition=Ready pod --all -n calico-system --timeout=300s

# Generate join command for worker nodes
echo ""
echo "=== Cluster Initialization Complete ==="
echo ""
echo "Run this command on ALL worker nodes (10.10.10.110-150):"
echo ""
sudo kubeadm token create --print-join-command
echo ""
echo "Save this command and run it on each worker node with sudo privileges"
