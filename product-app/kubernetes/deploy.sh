#!/bin/bash
# Deploy Product App to Kubernetes Cluster
# Run this on the Control Plane node (10.10.10.100)

set -e

NAMESPACE="default"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Deploying Product App to Kubernetes ==="
echo ""

echo "1. Applying ConfigMap..."
kubectl apply -f ${SCRIPT_DIR}/configmap.yaml

echo ""
echo "2. Applying Secret..."
kubectl apply -f ${SCRIPT_DIR}/secret.yaml

echo ""
echo "3. Applying Deployment..."
kubectl apply -f ${SCRIPT_DIR}/deployment.yaml

echo ""
echo "4. Applying Service..."
kubectl apply -f ${SCRIPT_DIR}/service.yaml

echo ""
echo "5. Waiting for pods to be ready..."
kubectl wait --for=condition=Ready pod -l app=product-app --timeout=120s

echo ""
echo "=== Deployment Complete ==="
echo ""
echo "Checking status..."
kubectl get pods -l app=product-app
echo ""
kubectl get svc product-app
echo ""
echo "Access the app at: http://10.10.10.110:30080"
echo "Or any node IP: http://<any-node-ip>:30080"
