#!/bin/bash
# Build and Push Docker Image to Docker Hub
# Run this from the Product_App directory

set -e

DOCKER_IMAGE="samindaadikari/product-app"
VERSION="v1"

echo "=== Building Docker Image ==="
echo "Image: ${DOCKER_IMAGE}:${VERSION}"

docker build -t ${DOCKER_IMAGE}:${VERSION} .
docker build -t ${DOCKER_IMAGE}:latest .

echo ""
echo "=== Pushing to Docker Hub ==="
echo ""

echo "Logging in to Docker Hub..."
docker login

echo ""
echo "Pushing ${DOCKER_IMAGE}:${VERSION}..."
docker push ${DOCKER_IMAGE}:${VERSION}

echo "Pushing ${DOCKER_IMAGE}:latest..."
docker push ${DOCKER_IMAGE}:latest

echo ""
echo "=== Build and Push Complete ==="
echo "Image available at: https://hub.docker.com/r/samindaadikari/product-app"
