# Product App - Kubernetes Deployment

Flask-based Point of Sale (POS) application deployed on Kubernetes cluster.

## Architecture

| Component | IP Address | Description |
|-----------|-------------|-------------|
| Control Plane | 10.10.10.100 | Kubernetes master node |
| App Node 1 | 10.10.10.110 | Worker node - Flask App Pod |
| App Node 2 | 10.10.10.120 | Worker node - Flask App Pod |
| App Node 3 | 10.10.10.130 | Worker node - Flask App Pod |
| App Node 4 | 10.10.10.140 | Worker node - Flask App Pod |
| App Node 5 | 10.10.10.150 | Worker node - Flask App Pod |
| DB Node | 10.10.10.160 | PostgreSQL 18 |

## Deployment

### Prerequisites

- Docker installed locally
- Docker Hub account (samindaadikari)
- kubectl configured on control plane
- Product_App repository cloned

### Step 1: Build and Push Docker Image

```bash
# From Product_App directory
cd Product_App

# Run build script
./build-image.sh

# Or manually:
docker build -t samindaadikari/product-app:v1 .
docker push samindaadikari/product-app:v1
```

### Step 2: Deploy to Kubernetes

```bash
# From kubernetes directory
cd kubernetes
./deploy.sh
```

### Step 3: Verify Deployment

```bash
./verify.sh
```

## Access

- **App URL**: http://10.10.10.110:30080
- **Any Node**: http://<any-node-ip>:30080

### Default Credentials

| Role | Username | Password |
|------|----------|----------|
| Admin | admin | admin123 |
| User | user | user123 |

## Files

```
product-app/
├── Dockerfile              # Container image definition
├── build-image.sh          # Build and push to Docker Hub
└── kubernetes/
    ├── configmap.yaml      # Environment configuration
    ├── secret.yaml         # Sensitive credentials
    ├── deployment.yaml     # 5 replica deployment
    ├── service.yaml        # NodePort service (30080)
    ├── deploy.sh           # Deploy to cluster
    └── verify.sh           # Verify deployment
```

## Configuration

### ConfigMap (configmap.yaml)

| Variable | Value | Description |
|----------|-------|-------------|
| DB_HOST | 10.10.10.160 | PostgreSQL host |
| DB_PORT | 5432 | PostgreSQL port |
| DB_NAME | product | Database name |
| SECRET_KEY | k8s-production... | Flask secret key |
| FLASK_ENV | production | Environment mode |
| FLASK_DEBUG | False | Debug mode |

### Secret (secret.yaml)

| Variable | Description |
|----------|-------------|
| DB_USER | postgres |
| DB_PASSWORD | postgres123 |
| JWT_SECRET_KEY | JWT signing key |
| DEFAULT_ADMIN_USER | admin |
| DEFAULT_ADMIN_PASSWORD | admin123 |

## Scaling

```bash
# Scale up
kubectl scale deployment product-app --replicas=10

# Scale down
kubectl scale deployment product-app --replicas=3
```

## Troubleshooting

```bash
# Check pod status
kubectl get pods -l app=product-app

# Check pod logs
kubectl logs <pod-name>

# Check pod details
kubectl describe pod <pod-name>

# Check service
kubectl get svc product-app
kubectl describe svc product-app

# Restart deployment
kubectl rollout restart deployment product-app
```

## Update Deployment

```bash
# 1. Build new image with version tag
docker build -t samindaadikari/product-app:v2 .
docker push samindaadikari/product-app:v2

# 2. Update deployment
kubectl set image deployment/product-app product-app=samindaadikari/product-app:v2

# 3. Verify rollout
kubectl rollout status deployment/product-app
```
