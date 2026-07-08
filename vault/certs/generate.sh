#!/bin/bash

set -e

mkdir -p .

echo "Generate Vault TLS cert"

openssl req -x509 -newkey rsa:4096 \
  -keyout server.key \
  -out server.crt \
  -days 365 \
  -nodes \
  -subj "/CN=localhost"