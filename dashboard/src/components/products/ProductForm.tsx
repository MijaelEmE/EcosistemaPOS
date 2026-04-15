import React from 'react';
import { useForm } from 'react-hook-form';
import { Product, CreateProductInput } from '@/types/product';
import { useCreateProduct, useUpdateProduct } from '@/hooks/useProducts';
import { X } from 'lucide-react';

interface ProductFormProps {
  product?: Product;
  onClose: () => void;
}

export default function ProductForm({ product, onClose }: ProductFormProps) {
  const isUpdate = !!product;
  const createMutation = useCreateProduct();
  const updateMutation = useUpdateProduct();

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm<CreateProductInput>({
    defaultValues: product
      ? {
          name: product.name,
          sku: product.sku,
          price_cents: product.price_cents / 100,
          category: product.category,
          stock_quantity: product.stock_quantity,
        }
      : {
          name: '',
          sku: '',
          price_cents: 0,
          category: '',
          stock_quantity: 0,
        },
  });

  const onSubmit = async (formData: CreateProductInput) => {
    try {
      const data = {
        ...formData,
        price_cents: Math.round(formData.price_cents * 100),
      };
      if (isUpdate && product) {
        await updateMutation.mutateAsync({ ...data, id: product.id });
      } else {
        await createMutation.mutateAsync(data);
      }
      onClose();
    } catch (error) {
      console.error('Error saving product:', error);
    }
  };

  const isLoading = createMutation.isPending || updateMutation.isPending;

  return (
    <div className="flex h-full flex-col bg-white shadow-xl">
      <div className="flex items-center justify-between px-4 py-6 sm:px-6">
        <h2 className="text-lg font-medium text-slate-900">
          {isUpdate ? 'Edit Product' : 'New Product'}
        </h2>
        <button
          type="button"
          className="rounded-md bg-white text-slate-400 hover:text-slate-500 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2"
          onClick={onClose}
        >
          <span className="sr-only">Close panel</span>
          <X className="h-6 w-6" aria-hidden="true" />
        </button>
      </div>

      <form onSubmit={handleSubmit(onSubmit)} className="flex flex-1 flex-col justify-between overflow-y-auto">
        <div className="px-4 sm:px-6">
          <div className="space-y-6 pb-5">
            <div>
              <label htmlFor="name" className="block text-sm font-medium text-slate-900">
                Name
              </label>
              <div className="mt-1">
                <input
                  type="text"
                  id="name"
                  {...register('name', { required: 'Name is required' })}
                  className="block w-full rounded-md border-slate-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm border p-2"
                />
                {errors.name && (
                  <p className="mt-2 text-sm text-red-600">{errors.name.message}</p>
                )}
              </div>
            </div>

            <div>
              <label htmlFor="sku" className="block text-sm font-medium text-slate-900">
                SKU
              </label>
              <div className="mt-1">
                <input
                  type="text"
                  id="sku"
                  {...register('sku', { required: 'SKU is required' })}
                  className="block w-full rounded-md border-slate-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm border p-2"
                />
                {errors.sku && (
                  <p className="mt-2 text-sm text-red-600">{errors.sku.message}</p>
                )}
              </div>
            </div>

            <div>
              <label htmlFor="category" className="block text-sm font-medium text-slate-900">
                Category
              </label>
              <div className="mt-1">
                <input
                  type="text"
                  id="category"
                  {...register('category')}
                  className="block w-full rounded-md border-slate-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm border p-2"
                />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-4">
              <div>
                <label htmlFor="price_cents" className="block text-sm font-medium text-slate-900">
                  Price
                </label>
                <div className="mt-1">
                  <input
                    type="number"
                    id="price_cents"
                    step="0.01"
                    {...register('price_cents', {
                      required: 'Price is required',
                      valueAsNumber: true,
                      min: { value: 0, message: 'Price must be positive' },
                    })}
                    className="block w-full rounded-md border-slate-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm border p-2"
                  />
                  {errors.price_cents && (
                    <p className="mt-2 text-sm text-red-600">{errors.price_cents.message}</p>
                  )}
                </div>
              </div>

              <div>
                <label htmlFor="stock_quantity" className="block text-sm font-medium text-slate-900">
                  Stock
                </label>
                <div className="mt-1">
                  <input
                    type="number"
                    id="stock_quantity"
                    {...register('stock_quantity', {
                      required: 'Stock is required',
                      valueAsNumber: true,
                      min: { value: 0, message: 'Stock cannot be negative' },
                    })}
                    className="block w-full rounded-md border-slate-300 shadow-sm focus:border-indigo-500 focus:ring-indigo-500 sm:text-sm border p-2"
                  />
                  {errors.stock_quantity && (
                    <p className="mt-2 text-sm text-red-600">{errors.stock_quantity.message}</p>
                  )}
                </div>
              </div>
            </div>
          </div>
        </div>

        <div className="flex flex-shrink-0 justify-end px-4 py-4 border-t border-slate-200">
          <button
            type="button"
            className="rounded-md border border-slate-300 bg-white py-2 px-4 text-sm font-medium text-slate-700 shadow-sm hover:bg-slate-50 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2"
            onClick={onClose}
          >
            Cancel
          </button>
          <button
            type="submit"
            disabled={isLoading}
            className="ml-4 inline-flex justify-center rounded-md border border-transparent bg-indigo-600 py-2 px-4 text-sm font-medium text-white shadow-sm hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:ring-offset-2 disabled:opacity-50"
          >
            {isLoading ? 'Saving...' : isUpdate ? 'Update' : 'Create'}
          </button>
        </div>
      </form>
    </div>
  );
}
