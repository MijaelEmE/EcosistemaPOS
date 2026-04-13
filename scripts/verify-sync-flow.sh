#!/bin/bash

# Verification script for pos-product-pull end-to-end flow
# This script creates a product via API and then triggers the Flutter sync to verify persistence.

API_URL=${API_URL:-"http://localhost:8080/api/v1"}
PRODUCT_ID=$(cat /proc/sys/kernel/random/uuid)
SKU="SYNC-$(date +%s)"
NAME="Sync Verification Product $SKU"
CATEGORY="Electronics"

echo "----------------------------------------------------------"
echo "🚀 Starting Sync Flow Verification"
echo "Product ID: $PRODUCT_ID"
echo "SKU:        $SKU"
echo "Category:   $CATEGORY"
echo "API URL:    $API_URL"
echo "----------------------------------------------------------"

# Step 1: Check if backend is alive
echo "Step 1: Checking backend health..."
if ! curl -s "$API_URL/products" > /dev/null; then
  echo "❌ Error: Backend is not reachable at $API_URL"
  echo "Please start the backend server before running this script."
  exit 1
fi
echo "✅ Backend is alive."

# Step 2: Create product via API
echo "Step 2: Creating product via API..."
curl -s -X POST "$API_URL/products" \
  -H "Content-Type: application/json" \
  -d "{
    \"id\": \"$PRODUCT_ID\",
    \"name\": \"$NAME\",
    \"sku\": \"$SKU\",
    \"price_cents\": 12500,
    \"category\": \"$CATEGORY\",
    \"stock_quantity\": 50
  }" > /dev/null

if [ $? -eq 0 ]; then
  echo "✅ Product creation request sent."
else
  echo "❌ Failed to send product creation request."
  exit 1
fi

# Step 3: Wait for projection to catch up (if applicable)
echo "Step 3: Waiting for backend projection (3s)..."
sleep 3

# Step 4: Run Flutter E2E verification test
echo "Step 4: Running Flutter E2E verification test..."
export VERIFY_PRODUCT_ID="$PRODUCT_ID"
export VERIFY_EXPECTED_CATEGORY="$CATEGORY"
export API_URL="$(echo $API_URL | sed 's/\/api\/v1//')" # Base URL for SyncService

cd pos_flutter
flutter test test/sync_e2e_verification_test.dart

if [ $? -eq 0 ]; then
  echo "----------------------------------------------------------"
  echo "✅ VERIFICATION SUCCESSFUL!"
  echo "End-to-end flow verified: API -> SyncService -> Drift DB"
  echo "Category field verified: '$CATEGORY' correctly populated."
  echo "----------------------------------------------------------"
else
  echo "----------------------------------------------------------"
  echo "❌ VERIFICATION FAILED!"
  echo "Check the Flutter test output above for details."
  echo "----------------------------------------------------------"
  exit 1
fi
