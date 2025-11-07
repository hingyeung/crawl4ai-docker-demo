#!/bin/bash

# Stop Crawl4AI container
# This script stops and removes the Crawl4AI Docker container
# Compatible with macOS and Synology NAS

set -e

# Configuration
CONTAINER_NAME="crawl4ai"

# Check if Docker is available
if ! command -v docker >/dev/null 2>&1; then
    echo "Error: Docker is not installed or not in PATH"
    exit 1
fi

# Check if Docker daemon is running
if ! docker info >/dev/null 2>&1; then
    echo "Error: Docker daemon is not running"
    exit 1
fi

# Check if container exists
if ! docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}\$"; then
    echo "Container '${CONTAINER_NAME}' does not exist."
    exit 0
fi

# Check if container is running
if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}\$"; then
    echo "Stopping Crawl4AI container..."
    docker stop "${CONTAINER_NAME}"
    echo "[OK] Container stopped"
else
    echo "Container '${CONTAINER_NAME}' is not running."
fi

# Remove the container
echo "Removing container..."
docker rm "${CONTAINER_NAME}"
echo "[OK] Container removed"
