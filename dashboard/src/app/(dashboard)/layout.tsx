import React from 'react';
import { LayoutDashboard, Box, ShoppingCart, Settings } from 'lucide-react';
import Link from 'next/link';

export default function DashboardLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const navigation = [
    { name: 'Dashboard', href: '/', icon: LayoutDashboard },
    { name: 'Products', href: '/products', icon: Box },
    { name: 'Sales', href: '/sales', icon: ShoppingCart },
    { name: 'Settings', href: '/settings', icon: Settings },
  ];

  return (
    <div className="flex min-h-screen bg-slate-100 font-sans" suppressHydrationWarning>
      {/* Sidebar */}
      <div className="w-64 bg-slate-900 text-white flex-shrink-0" suppressHydrationWarning>
        <div className="p-6">
          <h1 className="text-xl font-bold tracking-tight text-white">EcosistemaPOS</h1>
        </div>
        <nav className="mt-6 px-4 space-y-2" suppressHydrationWarning>
          {navigation.map((item) => (
            <Link
              key={item.name}
              href={item.href}
              className="flex items-center gap-3 px-3 py-2 rounded-md hover:bg-slate-800 transition-colors text-slate-300 hover:text-white"
            >
              <item.icon className="h-5 w-5" />
              {item.name}
            </Link>
          ))}
        </nav>
      </div>

      {/* Main content */}
      <div className="flex-1 flex flex-col min-w-0 overflow-hidden" suppressHydrationWarning>
        <header className="bg-white shadow-sm h-16 flex items-center px-8 z-10 flex-shrink-0">
          <h2 className="text-lg font-semibold text-slate-800">Backoffice</h2>
        </header>
        <main className="flex-1 overflow-y-auto p-8">
          {children}
        </main>
      </div>
    </div>
  );
}
