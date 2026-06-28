import { Check, X } from "lucide-react";

const roles = ["Gerente", "Supervisor", "Chofer", "Almacén", "Ventas"];
const permissions = [
  { name: "Start Route", ger: true, sup: true, cho: true, alm: false, ven: false },
  { name: "Approve Refusal", ger: true, sup: true, cho: false, alm: false, ven: false },
  { name: "Create Internal Note", ger: true, sup: true, cho: true, alm: true, ven: true },
  { name: "Modify Users", ger: true, sup: false, cho: false, alm: false, ven: false },
  { name: "View Reports", ger: true, sup: true, cho: false, alm: false, ven: true },
  { name: "Incident Quick Action", ger: true, sup: true, cho: false, alm: false, ven: false },
];

export default function PermissionsPage() {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Permission Matrix</h1>
        <p className="text-slate-500">Fine-tune what each role can perform through the AI assistant.</p>
      </div>

      <div className="overflow-x-auto rounded-xl border bg-white shadow-sm">
        <table className="w-full text-left">
          <thead className="border-b bg-slate-50 text-xs font-semibold uppercase text-slate-500">
            <tr>
              <th className="px-6 py-4">Permission / Action</th>
              {roles.map((role) => (
                <th key={role} className="px-6 py-4 text-center">{role}</th>
              ))}
            </tr>
          </thead>
          <tbody className="divide-y text-sm text-slate-600">
            {permissions.map((perm) => (
              <tr key={perm.name} className="hover:bg-slate-50">
                <td className="px-6 py-4 font-medium text-slate-900">{perm.name}</td>
                <td className="px-6 py-4 text-center">
                  {perm.ger ? <Check className="mx-auto h-5 w-5 text-emerald-500" /> : <X className="mx-auto h-5 w-5 text-slate-300" />}
                </td>
                <td className="px-6 py-4 text-center">
                  {perm.sup ? <Check className="mx-auto h-5 w-5 text-emerald-500" /> : <X className="mx-auto h-5 w-5 text-slate-300" />}
                </td>
                <td className="px-6 py-4 text-center">
                  {perm.cho ? <Check className="mx-auto h-5 w-5 text-emerald-500" /> : <X className="mx-auto h-5 w-5 text-slate-300" />}
                </td>
                <td className="px-6 py-4 text-center">
                  {perm.alm ? <Check className="mx-auto h-5 w-5 text-emerald-500" /> : <X className="mx-auto h-5 w-5 text-slate-300" />}
                </td>
                <td className="px-6 py-4 text-center">
                  {perm.ven ? <Check className="mx-auto h-5 w-5 text-emerald-500" /> : <X className="mx-auto h-5 w-5 text-slate-300" />}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
