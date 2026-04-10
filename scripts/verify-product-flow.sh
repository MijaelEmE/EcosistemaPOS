#!/bin/bash

# Verification script for backoffice-products full flow
# This script assumes the backend is running on http://localhost:8080

API_URL="http://localhost:8080/api/v1"
PRODUCT_ID=$(cat /proc/sys/kernel/random/uuid)
SKU="V-$(date +%s)"
NAME="Verification Product $SKU"

echo "Step 1: Creating product via API..."
curl -s -X POST "$API_URL/products" \
  -H "Content-Type: application/json" \
  -d "{
    \"id\": \"$PRODUCT_ID\",
    \"name\": \"$NAME\",
    \"sku\": \"$SKU\",
    \"price_cents\": 9900,
    \"category\": \"Testing\",
    \"stock_quantity\": 100
  }" > /dev/null

if [ $? -eq 0 ]; then
  echo "✅ Product creation command sent successfully."
else
  echo "❌ Failed to send product creation command."
  exit 1
fi

echo "Step 2: Verifying product in list (Read Model)..."
echo "Polling for 5 seconds to allow projection to catch up..."

FOUND=false
for i in {1..5}; do
  sleep 1
  RESPONSE=$(curl -s "$API_URL/products")
  if echo "$RESPONSE" | grep -q "$SKU"; then
    FOUND=true
    break
  fi
  echo "Waiting... ($i)"
done

if [ "$FOUND" = true ]; then
  echo "✅ Product found in read model list!"
  echo "Flow verified: Command -> Event -> Projection -> Read Model List"
else
  echo "❌ Product NOT found in read model after 5 seconds."
  echo "Check backend logs for projection worker errors."
  exit 1
fi

echo "Step 3: Verifying single product details..."
DETAILS=$(curl -s "$API_URL/products/$PRODUCT_ID")
if echo "$DETAILS" | grep -q "$SKU"; then
  echo "✅ Single product retrieval verified."
else
  echo "❌ Failed to retrieve product details."
  exit 1
fi

echo "--- VERIFICATION COMPLETE ---"
