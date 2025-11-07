#!/bin/bash

# Start Crawl4AI container in background
# This script runs the Crawl4AI Docker container with the necessary configuration
# Compatible with macOS and Synology NAS

set -e

# Configuration
CONTAINER_NAME="crawl4ai"
IMAGE="unclecode/crawl4ai:latest"
PORT=11235

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_FILE="${SCRIPT_DIR}/config.yml"
ENV_FILE="${SCRIPT_DIR}/.llm.env"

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

# Check if container is already running
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}\$"; then
    echo "Container '${CONTAINER_NAME}' already exists."

    # Check if it's running
    if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}\$"; then
        echo "Container is already running."
        exit 0
    else
        echo "Starting existing container..."
        docker start "${CONTAINER_NAME}"
        echo "[OK] Container started successfully"
        exit 0
    fi
fi

# Check if required files exist
if [ ! -f "${CONFIG_FILE}" ]; then
    echo "Error: config.yml not found at ${CONFIG_FILE}"
    exit 1
fi

if [ ! -f "${ENV_FILE}" ]; then
    echo "Warning: .llm.env not found at ${ENV_FILE}"
    echo "LLM features may not work without proper configuration."
fi

echo "Starting Crawl4AI container in background..."
docker run -d \
    --name "${CONTAINER_NAME}" \
    --env-file "${ENV_FILE}" \
    -p "${PORT}:${PORT}" \
    --shm-size=1g \
    -v "${CONFIG_FILE}:/app/config.yml" \
    "${IMAGE}"

echo "[OK] Crawl4AI container started successfully"
echo "  - Container name: ${CONTAINER_NAME}"
echo "  - Port: ${PORT}"
echo "  - Playground: http://localhost:${PORT}/playground/"
echo "  - API docs: http://localhost:${PORT}/docs"
echo ""
echo "To view logs: docker logs -f ${CONTAINER_NAME}"
echo "To stop: ./stop-crawl4ai.sh"
