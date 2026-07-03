#!/bin/bash

set -e

NETWORK_NAME="devboard-net"

echo "========================================"
echo "Starting DevBoard Containers"
echo "========================================"

# Create .env if it doesn't exist
if [ ! -f ".env" ]; then
    if [ -f ".env.example" ]; then
        echo "Creating .env from .env.example..."
        cp .env.example .env
    else
        echo "Error: .env.example not found!"
        exit 1
    fi
fi

# Create Docker network if it doesn't exist
if ! docker network inspect "$NETWORK_NAME" >/dev/null 2>&1; then
    echo "Creating Docker network..."
    docker network create "$NETWORK_NAME"
fi

# Remove existing containers
echo "Removing existing containers..."
docker rm -f postgres backend frontend >/dev/null 2>&1 || true

echo "Starting PostgreSQL..."

MSYS_NO_PATHCONV=1 docker run -d \
    --name postgres \
    --network "$NETWORK_NAME" \
    --env-file .env \
    -v "/e/Docker-prakash/ThireTire_app/devboard/init/postgres:/docker-entrypoint-initdb.d:ro" \
    -p 5432:5432 \
    postgres:16-alpine

echo "Waiting for PostgreSQL to initialize..."
sleep 10

echo "Starting Backend..."

docker run -d \
    --name backend \
    --network "$NETWORK_NAME" \
    -e PORT=8080 \
    -e POSTGRES_URL="postgres://devboard:devboard@postgres:5432/devboard?sslmode=disable" \
    -p 8081:8080 \
    devboard-bk

echo "Starting Frontend..."

docker run -d \
    --name frontend \
    --network "$NETWORK_NAME" \
    -p 8080:4173 \
    devboard-fe

echo ""
echo "========================================"
echo "All containers started successfully!"
echo "========================================"
echo "Frontend : http://localhost:8080"
echo "Backend  : http://localhost:8081"
echo "PostgreSQL: localhost:5432"
echo ""
echo "Running Containers:"
docker ps
