#!/bin/bash

# Verification Script for pos-ui-refinement-and-fixes
# This script tests the end-to-end price flow:
# Dashboard-like POST -> Backend DB check -> POS API check.

set -e

# Configuration
API_URL=${API_URL:-"http://localhost:8080"}
DB_URL=${DB_URL:-"postgres://user:password@localhost:5432/ecosistema_pos?sslmode=disable"}
PRODUCT_ID=$(uuidgen)
PRODUCT_NAME="Test Product $(date +%s)"
PRODUCT_SKU="SKU-$(date +%s)"
PRICE_CENTS=2999 # $29.99

echo "--- Phase 4.1: Verifying End-to-End Price Flow ---"

# 1. Dashboard-like POST to create a product
echo "1. Creating product via Dashboard-like POST (using 'price_cents')..."
CREATE_RESPONSE=$(curl -s -X POST "$API_URL/products" \
  -H "Content-Type: application/json" \
  -d "{
    \"id\": \"$PRODUCT_ID\",
    \"name\": \"$PRODUCT_NAME\",
    \"sku\": \"$PRODUCT_SKU\",
    \"price_cents\": $PRICE_CENTS,
    \"category\": \"Test\",
    \"stock_quantity\": 100
  }")

CREATED_ID=$(echo $CREATE_RESPONSE | jq -r '.id')

if [ "$CREATED_ID" != "$PRODUCT_ID" ]; then
  echo "❌ Error: Failed to create product. Response: $CREATE_RESPONSE"
  exit 1
fi

echo "✅ Product created with ID: $PRODUCT_ID"

# Wait a moment for the projection worker to update the read model
echo "Waiting for projection worker (2s)..."
sleep 2

# 2. Backend DB check
echo "2. Checking Backend DB (Postgres) for 'price_cents' column and value..."
DB_PRICE=$(psql "$DB_URL" -t -A -c "SELECT price_cents FROM products WHERE id = '$PRODUCT_ID'")

if [ "$DB_PRICE" == "$PRICE_CENTS" ]; then
  echo "✅ DB check passed: price_cents is $DB_PRICE"
else
  echo "❌ DB check failed: Expected $PRICE_CENTS, got '$DB_PRICE'"
  exit 1
fi

# 3. POS API check
echo "3. Checking POS API (GET /products/:id) for 'price_cents'..."
API_RESPONSE=$(curl -s "$API_URL/products/$PRODUCT_ID")
API_PRICE=$(echo $API_RESPONSE | jq -r '.price_cents')

if [ "$API_PRICE" == "$PRICE_CENTS" ]; then
  echo "✅ POS API check passed: price_cents is $API_PRICE"
else
  echo "❌ POS API check failed: Expected $PRICE_CENTS, got '$API_PRICE'"
  exit 1
fi

echo "--- Verification Successful ---"
echo "All checks passed for 'price_cents' rename and end-to-end flow."
