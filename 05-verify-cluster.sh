#!/bin/bash
# Cluster Verification Script
# Run from Control Plane (10.10.10.100) after all nodes join

echo "=== Kubernetes Cluster Verification ==="
echo ""

echo "1. Checking cluster nodes status..."
kubectl get nodes -o wide
echo ""

echo "2. Checking all pods status..."
kubectl get pods --all-namespaces -o wide
echo ""

echo "3. Checking cluster info..."
kubectl cluster-info
echo ""

echo "4. Checking Calico system pods..."
kubectl get pods -n calico-system
echo ""

echo "5. Testing cluster DNS..."
kubectl run dns-test --image=busybox:1.28 --rm -it --restart=Never -- nslookup kubernetes.default
echo ""

echo "=== Verification Complete ==="
