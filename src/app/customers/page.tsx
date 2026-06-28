import { Briefcase, MapPin, Phone, Mail, MoreVertical, Plus } from "lucide-react";

const customers = [
  { id: 1, name: "Supermercados Nacional", type: "Key Account", contact: "Juan Valdez", phone: "809-555-0101", address: "Av. Churchill #102, Santo Domingo", status: "Verified" },
  { id: 2, name: "Colmado La Fe", type: "Standard", contact: "Maria Lopez", phone: "809-555-0102", address: "Calle Duarte #5, Santiago", status: "Verified" },
  { id: 3, name: "Restaurante El Lago", type: "Standard", contact: "Pedro Ruiz", phone: "809-555-0103", address: "Anacaona #44, Santo Domingo", status: "Pending" },
];

export default function CustomersPage() {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Verified Customers</h1>
          <p className="text-slate-500">Manage your business client roster and their details.</p>
        </div>
        <button className="flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2 text-sm font-medium text-white hover:bg-blue-700">
          <Plus className="h-4 w-4" />
          Add Customer
        </button>
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2 xl:grid-cols-3">
        {customers.map((customer) => (
          <div key={customer.id} className="rounded-xl border bg-white p-6 shadow-sm">
            <div className="flex items-start justify-between">
              <div className="flex items-center gap-3">
                <div className="h-10 w-10 rounded-full bg-slate-100 flex items-center justify-center">
                  <Briefcase className="h-5 w-5 text-slate-600" />
                </div>
                <div>
                  <h3 className="font-bold text-slate-900">{customer.name}</h3>
                  <span className="inline-flex items-center rounded-full bg-slate-100 px-2 py-0.5 text-[10px] font-medium text-slate-600">
                    {customer.type}
                  </span>
                </div>
              </div>
              <button className="text-slate-400 hover:text-slate-600">
                <MoreVertical className="h-5 w-5" />
              </button>
            </div>
            <div className="mt-6 space-y-3">
              <div className="flex items-center gap-3 text-sm text-slate-500">
                <MapPin className="h-4 w-4 flex-shrink-0" />
                <span>{customer.address}</span>
              </div>
              <div className="flex items-center gap-3 text-sm text-slate-500">
                <Phone className="h-4 w-4 flex-shrink-0" />
                <span>{customer.phone}</span>
              </div>
              <div className="flex items-center gap-3 text-sm text-slate-500">
                <Mail className="h-4 w-4 flex-shrink-0" />
                <span>{customer.contact.toLowerCase().replace(" ", ".")}@example.com</span>
              </div>
            </div>
            <div className="mt-6 flex items-center justify-between border-t pt-4">
               <span className={`text-xs font-medium ${customer.status === "Verified" ? "text-emerald-600" : "text-amber-600"}`}>
                 {customer.status}
               </span>
               <button className="text-xs font-bold text-blue-600 hover:underline">View History</button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
