#!/usr/bin/env bash
# deploy.sh - Build the portfolio image, replace the container, then health-check it.
# Usage: ./scripts/deploy.sh [image-tag]   (default image tag: mysite:1.0)

set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
IMAGE_NAME="${1:-mysite:1.0}"
CONTAINER_NAME="portfolio"

# Check inputs before doing any work.
if ! command -v docker >/dev/null 2>&1; then
  echo "Error: docker is not installed or not in PATH." >&2
  exit 1
fi
if [ ! -f "$PROJECT_DIR/Dockerfile" ]; then
  echo "Error: Dockerfile not found in $PROJECT_DIR" >&2
  exit 1
fi
if [ ! -d "$PROJECT_DIR/site" ]; then
  echo "Error: site folder not found in $PROJECT_DIR" >&2
  exit 1
fi

echo "Building image $IMAGE_NAME ..."
if ! docker build -t "$IMAGE_NAME" "$PROJECT_DIR"; then
  echo "Error: docker build failed." >&2
  exit 1
fi

# Stop and remove the old container if it exists.
if docker ps -a --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"; then
  echo "Stopping old container $CONTAINER_NAME ..."
  if ! docker stop "$CONTAINER_NAME"; then
    echo "Error: could not stop old container." >&2
    exit 1
  fi
  if ! docker rm "$CONTAINER_NAME"; then
    echo "Error: could not remove old container." >&2
    exit 1
  fi
fi

echo "Starting container $CONTAINER_NAME ..."
if ! docker run -d --name "$CONTAINER_NAME" --restart unless-stopped -p 80:80 "$IMAGE_NAME"; then
  echo "Error: could not start container." >&2
  exit 1
fi

# Give nginx a moment to start, then check the site answers.
sleep 2
if ! "$SCRIPT_DIR/healthcheck.sh"; then
  echo "Error: health check failed after deploy." >&2
  exit 1
fi

echo "Deploy successful: $CONTAINER_NAME is running from $IMAGE_NAME"
exit 0
