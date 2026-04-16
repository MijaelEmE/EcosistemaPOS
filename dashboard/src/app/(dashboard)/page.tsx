import React from 'react';
import { Box, ShoppingCart, TrendingUp, Users } from 'lucide-react';

export default function DashboardPage() {
  const stats = [
    { name: 'Total Products', value: '0', icon: Box, color: 'bg-blue-500' },
    { name: 'Total Sales', value: '$0.00', icon: ShoppingCart, color: 'bg-green-500' },
    { name: 'Total Customers', value: '0', icon: Users, color: 'bg-purple-500' },
    { name: 'Revenue', value: '$0.00', icon: TrendingUp, color: 'bg-orange-500' },
  ];

  return (
    <div className="space-y-8" suppressHydrationWarning>
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Dashboard Overview</h1>
        <p className="mt-2 text-sm text-slate-700">Welcome to your EcosistemaPOS backoffice.</p>
      </div>

      <div className="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4" suppressHydrationWarning>
        {stats.map((item) => (
          <div key={item.name} className="overflow-hidden rounded-lg bg-white shadow">
            <div className="p-5">
              <div className="flex items-center">
                <div className={`flex-shrink-0 rounded-md p-3 ${item.color}`}>
                  <item.icon className="h-6 w-6 text-white" aria-hidden="true" />
                </div>
                <div className="ml-5 w-0 flex-1">
                  <dl>
                    <dt className="truncate text-sm font-medium text-slate-500">{item.name}</dt>
                    <dd>
                      <div className="text-lg font-medium text-slate-900">{item.value}</div>
                    </dd>
                  </dl>
                </div>
              </div>
            </div>
          </div>
        ))}
      </div>

      <div className="rounded-lg bg-white p-8 shadow text-center">
        <h3 className="text-lg font-medium text-slate-900">Get started by managing your products</h3>
        <p className="mt-2 text-slate-500">Go to the products page to add your first items to the inventory.</p>
      </div>
    </div>
  );
}
