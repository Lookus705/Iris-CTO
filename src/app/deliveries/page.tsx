import { Search, Filter, MoreVertical, Package } from "lucide-react";

const deliveries = [
  { id: "ORD-7281", customer: "Supermercados Nacional", address: "Av. Churchill #102", items: 45, status: "Delivered", date: "2024-06-22" },
  { id: "ORD-7282", customer: "Colmado La Fe", address: "Calle Duarte #5", items: 12, status: "In Transit", date: "2024-06-22" },
  { id: "ORD-7283", customer: "Restaurante El Lago", address: "Anacaona #44", items: 28, status: "Pending", date: "2024-06-23" },
  { id: "ORD-7284", customer: "Farmacia Carol", address: "Lincoln #88", items: 5, status: "Cancelled", date: "2024-06-21" },
];

export default function DeliveriesPage() {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Deliveries & Orders</h1>
          <p className="text-slate-500">Track all orders and their delivery status.</p>
        </div>
      </div>

      <div className="flex items-center gap-4">
        <div className="flex flex-1 items-center gap-3 rounded-lg border bg-white px-3 py-2 text-slate-500 shadow-sm">
          <Search className="h-4 w-4" />
          <input type="text" placeholder="Search orders..." className="bg-transparent text-sm outline-none w-full" />
        </div>
        <button className="flex items-center gap-2 rounded-lg border bg-white px-4 py-2 text-sm font-medium text-slate-700 shadow-sm hover:bg-slate-50">
          <Filter className="h-4 w-4" />
          Filters
        </button>
      </div>

      <div className="overflow-hidden rounded-xl border bg-white shadow-sm">
        <table className="w-full text-left">
          <thead className="border-b bg-slate-50 text-xs font-semibold uppercase text-slate-500">
            <tr>
              <th className="px-6 py-4">Order ID</th>
              <th className="px-6 py-4">Customer</th>
              <th className="px-6 py-4">Status</th>
              <th className="px-6 py-4">Date</th>
              <th className="px-6 py-4 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y text-sm text-slate-600">
            {deliveries.map((delivery) => (
              <tr key={delivery.id} className="hover:bg-slate-50">
                <td className="px-6 py-4 font-medium text-blue-600">{delivery.id}</td>
                <td className="px-6 py-4">
                  <div className="text-slate-900 font-medium">{delivery.customer}</div>
                  <div className="text-xs text-slate-400">{delivery.address}</div>
                </td>
                <td className="px-6 py-4">
                  <span className={`inline-flex items-center rounded-full px-2 py-1 text-xs font-medium ${
                    delivery.status === "Delivered" ? "bg-emerald-50 text-emerald-700" :
                    delivery.status === "In Transit" ? "bg-blue-50 text-blue-700" :
                    delivery.status === "Pending" ? "bg-amber-50 text-amber-700" :
                    "bg-red-50 text-red-700"
                  }`}>
                    {delivery.status}
                  </span>
                </td>
                <td className="px-6 py-4 text-slate-500">{delivery.date}</td>
                <td className="px-6 py-4 text-right">
                  <button className="text-slate-400 hover:text-slate-600">
                    <MoreVertical className="h-5 w-5" />
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
