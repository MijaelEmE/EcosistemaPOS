export interface Product {
  id: string;
  name: string;
  sku: string;
  price_cents: number;
  category?: string;
  stock_quantity: number;
  created_at: string;
  updated_at: string;
}

export interface CreateProductInput {
  name: string;
  sku: string;
  price_cents: number;
  category?: string;
  stock_quantity: number;
}

export interface UpdateProductInput extends Partial<Omit<CreateProductInput, 'id'>> {
  id: string;
}
