import { Shield, Plus } from "lucide-react";

const roles = [
  { name: "Gerente", users: 2, color: "text-blue-600", bg: "bg-blue-100" },
  { name: "Supervisor", users: 5, color: "text-amber-600", bg: "bg-amber-100" },
  { name: "Chofer", users: 15, color: "text-purple-600", bg: "bg-purple-100" },
  { name: "Almacén", users: 8, color: "text-emerald-600", bg: "bg-emerald-100" },
  { name: "Ventas", users: 10, color: "text-pink-600", bg: "bg-pink-100" },
];

export default function RolesPage() {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Role Management</h1>
          <p className="text-slate-500">Define roles and manage their associations.</p>
        </div>
        <button className="flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2 text-sm font-medium text-white hover:bg-blue-700">
          <Plus className="h-4 w-4" />
          Create Role
        </button>
      </div>

      <div className="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3">
        {roles.map((role) => (
          <div key={role.name} className="rounded-xl border bg-white p-6 shadow-sm">
            <div className="flex items-center gap-4">
              <div className={`rounded-lg ${role.bg} p-3`}>
                <Shield className={`h-6 w-6 ${role.color}`} />
              </div>
              <div>
                <h3 className="font-semibold text-slate-900">{role.name}</h3>
                <p className="text-sm text-slate-500">{role.users} active users</p>
              </div>
            </div>
            <div className="mt-6 flex gap-3">
              <button className="flex-1 rounded-lg border px-3 py-2 text-xs font-medium text-slate-700 hover:bg-slate-50">
                View Users
              </button>
              <button className="flex-1 rounded-lg border px-3 py-2 text-xs font-medium text-slate-700 hover:bg-slate-50">
                Edit Role
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
