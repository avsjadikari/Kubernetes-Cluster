#!/bin/bash
# Verify Product App Deployment
# Run this on the Control Plane node (10.10.10.100)

echo "=== Product App Deployment Verification ==="
echo ""

echo "1. Checking Pods..."
kubectl get pods -l app=product-app -o wide
echo ""

echo "2. Checking Services..."
kubectl get svc product-app
echo ""

echo "3. Checking Pod Logs (last 20 lines)..."
POD_NAME=$(kubectl get pods -l app=product-app -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ -n "$POD_NAME" ]; then
    kubectl logs $POD_NAME --tail=20
else
    echo "No pods found"
fi
echo ""

echo "4. Testing App Endpoint..."
curl -s -o /dev/null -w "%{http_code}" http://localhost:30080 || echo "Service not accessible from control plane"
echo ""

echo "5. Node Distribution..."
kubectl get pods -l app=product-app -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.spec.nodeName}{"\t"}{.status.podIP}{"\n"}{end}'
echo ""

echo "=== Verification Complete ==="
