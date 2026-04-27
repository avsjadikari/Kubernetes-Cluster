#!/bin/bash
# Kubernetes Dashboard Setup
# Run this on Control Plane (10.10.10.100) ONLY

set -e

echo "=== Kubernetes Dashboard Installation ==="

# Deploy Kubernetes Dashboard
kubectl apply -f https://raw.githubusercontent.com/kubernetes/dashboard/v2.7.0/aio/deploy/recommended.yaml

# Create admin user for dashboard access
cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: ServiceAccount
metadata:
  name: admin-user
  namespace: kubernetes-dashboard
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: admin-user
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-admin
subjects:
- kind: ServiceAccount
  name: admin-user
  namespace: kubernetes-dashboard
EOF

# Wait for dashboard pods to be ready
echo "Waiting for dashboard pods to be ready..."
kubectl wait --for=condition=Ready pod --all -n kubernetes-dashboard --timeout=120s

echo ""
echo "=== Dashboard Installation Complete ==="
echo ""
echo "=== Access Dashboard ==="
echo ""
echo "Option 1: kubectl proxy (Recommended for local access)"
echo "  kubectl proxy"
echo "  Then open: http://localhost:8001/api/v1/namespaces/kubernetes-dashboard/services/https:kubernetes-dashboard:/proxy/"
echo ""
echo "Option 2: NodePort access (External access)"
echo "  kubectl patch svc kubernetes-dashboard -n kubernetes-dashboard -p '{\"spec\": {\"type\": \"NodePort\"}}'"
echo "  Then access via: https://<any-node-ip>:30000"
echo ""
echo "Option 3: API Server access (External access)"
echo "  kubectl describe svc kubernetes-dashboard -n kubernetes-dashboard"
echo "  Note the HTTPS port, then access via: https://10.10.10.100:6443/api/v1/namespaces/kubernetes-dashboard/services/https:kubernetes-dashboard:/proxy/"
echo ""
echo "=== Get Admin Token ==="
kubectl -n kubernetes-dashboard create token admin-user
echo ""
echo "Copy this token to login on the dashboard"
