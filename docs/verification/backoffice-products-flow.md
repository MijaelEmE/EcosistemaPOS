# Verification: Backoffice Products Full Flow

This document describes how to verify the end-to-end flow of the product management system, from UI/API to the updated read model.

## 1. Automated Verification

You can run the provided script to verify the backend flow (API -> Event Store -> Projection -> Read Model):

```bash
./scripts/verify-product-flow.sh
```

## 2. Manual Verification (E2E)

### Step 1: Start the environment
Ensure the backend and dashboard are running.
- Backend: `cd backend && go run cmd/api/main.go`
- Dashboard: `cd dashboard && npm run dev`

### Step 2: Open Product List
Navigate to `http://localhost:3000/products`.

### Step 3: Create a Product
1. Click on **"Add Product"** (Slide-over panel should open).
2. Fill in the fields:
   - **Name**: "Craft Beer"
   - **SKU**: "BEER-001"
   - **Price**: "5.50"
   - **Stock**: "24"
3. Click **"Save"**.

### Step 4: Verify Command & Event
In the backend logs, you should see:
```
[INFO] Handling CreateProduct command for SKU BEER-001
[INFO] Appended ProductCreated event to stream <uuid>
```
Check the `events` table in PostgreSQL:
```sql
SELECT * FROM events WHERE type = 'ProductCreated' ORDER BY created_at DESC LIMIT 1;
```

### Step 5: Verify Projection
The projection worker should log the processing:
```
[INFO] Processing event ProductCreated (sequence <n>)
[INFO] Upserted product BEER-001 into read model
```
Check the `products` table:
```sql
SELECT * FROM products WHERE sku = 'BEER-001';
```

### Step 6: Verify UI Update
The product list should automatically refresh (via TanStack Query invalidation) and show the new product "Craft Beer".

## 3. Edge Cases to Verify
- **SKU Uniqueness**: Try creating a second product with the same SKU. The UI/API should return an error.
- **Negative Values**: Try entering a negative price or stock. Validation should block it.
- **Concurrency**: Update the same product from two different tabs. The second update might fail if the version doesn't match (Optimistic Concurrency Control).
