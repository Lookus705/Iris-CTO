import { AlertTriangle, MessageCircle, CheckCircle, XCircle } from "lucide-react";

const incidents = [
  { id: "INC-501", route: "RT-101", driver: "Carlos Mendez", type: "Cargo Damage", severity: "High", status: "Pending", time: "10 mins ago" },
  { id: "INC-502", route: "RT-102", driver: "Juan Perez", type: "Traffic Delay", severity: "Low", status: "Resolved", time: "1 hour ago" },
  { id: "INC-503", route: "RT-101", driver: "Carlos Mendez", type: "Client Not Present", severity: "Medium", status: "In Progress", time: "2 hours ago" },
];

export default function IncidentsPage() {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Incident Logs</h1>
        <p className="text-slate-500">View and resolve issues reported by the field team.</p>
      </div>

      <div className="space-y-4">
        {incidents.map((incident) => (
          <div key={incident.id} className="rounded-xl border bg-white p-6 shadow-sm">
            <div className="flex items-start justify-between">
              <div className="flex gap-4">
                <div className={`mt-1 rounded-full p-2 ${
                  incident.severity === "High" ? "bg-red-100" :
                  incident.severity === "Medium" ? "bg-amber-100" :
                  "bg-blue-100"
                }`}>
                  <AlertTriangle className={`h-5 w-5 ${
                    incident.severity === "High" ? "text-red-600" :
                    incident.severity === "Medium" ? "text-amber-600" :
                    "text-blue-600"
                  }`} />
                </div>
                <div>
                  <div className="flex items-center gap-2">
                    <h3 className="font-bold text-slate-900">{incident.type}</h3>
                    <span className="text-xs font-medium text-slate-400">• {incident.time}</span>
                  </div>
                  <p className="text-sm text-slate-500">Reported by {incident.driver} on route {incident.route}</p>
                  <div className="mt-4 flex items-center gap-4">
                    <span className={`inline-flex items-center rounded-full px-2 py-0.5 text-xs font-medium ${
                      incident.status === "Pending" ? "bg-red-50 text-red-700" :
                      incident.status === "In Progress" ? "bg-amber-50 text-amber-700" :
                      "bg-emerald-50 text-emerald-700"
                    }`}>
                      {incident.status}
                    </span>
                    <button className="flex items-center gap-1 text-xs font-medium text-blue-600 hover:underline">
                      <MessageCircle className="h-3.5 w-3.5" />
                      View Conversation
                    </button>
                  </div>
                </div>
              </div>
              <div className="flex gap-2">
                <button className="flex items-center gap-1 rounded-lg border border-emerald-200 bg-emerald-50 px-3 py-1.5 text-xs font-medium text-emerald-700 hover:bg-emerald-100">
                  <CheckCircle className="h-3.5 w-3.5" />
                  Resolve
                </button>
                <button className="flex items-center gap-1 rounded-lg border border-slate-200 bg-white px-3 py-1.5 text-xs font-medium text-slate-700 hover:bg-slate-50">
                  <XCircle className="h-3.5 w-3.5" />
                  Dismiss
                </button>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
