import {
  Truck,
  AlertTriangle,
  CheckCircle,
  MessageSquare,
  TrendingUp,
  Bot,
} from "lucide-react";

const stats = [
  {
    name: "Active Deliveries",
    value: "24",
    icon: Truck,
    color: "text-blue-600",
    bg: "bg-blue-100",
  },
  {
    name: "Open Incidents",
    value: "3",
    icon: AlertTriangle,
    color: "text-amber-600",
    bg: "bg-amber-100",
  },
  {
    name: "Pending Approvals",
    value: "12",
    icon: CheckCircle,
    color: "text-emerald-600",
    bg: "bg-emerald-100",
  },
  {
    name: "AI Interactions (Today)",
    value: "156",
    icon: MessageSquare,
    color: "text-purple-600",
    bg: "bg-purple-100",
  },
];

export default function DashboardPage() {
  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Operations Overview</h1>
        <p className="text-slate-500">Real-time status of your logistics network.</p>
      </div>

      <div className="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-4">
        {stats.map((stat) => (
          <div
            key={stat.name}
            className="flex items-center gap-4 rounded-xl border bg-white p-6 shadow-sm"
          >
            <div className={`rounded-lg ${stat.bg} p-3`}>
              <stat.icon className={`h-6 w-6 ${stat.color}`} />
            </div>
            <div>
              <p className="text-sm font-medium text-slate-500">{stat.name}</p>
              <p className="text-2xl font-bold text-slate-900">{stat.value}</p>
            </div>
          </div>
        ))}
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <div className="rounded-xl border bg-white shadow-sm">
          <div className="border-b px-6 py-4">
            <h2 className="font-semibold text-slate-900">Active Routes</h2>
          </div>
          <div className="p-6">
            <div className="space-y-4">
              {[1, 2, 3].map((i) => (
                <div key={i} className="flex items-center justify-between rounded-lg border p-4">
                  <div className="flex items-center gap-3">
                    <div className="h-10 w-10 rounded-full bg-slate-100 flex items-center justify-center">
                      <Truck className="h-5 w-5 text-slate-600" />
                    </div>
                    <div>
                      <p className="text-sm font-medium text-slate-900">Route #{1000 + i}</p>
                      <p className="text-xs text-slate-500">Driver: Carlos Mendez</p>
                    </div>
                  </div>
                  <div className="text-right">
                    <span className="inline-flex items-center rounded-full bg-blue-50 px-2 py-1 text-xs font-medium text-blue-700">
                      In Transit
                    </span>
                    <p className="mt-1 text-xs text-slate-400">Next stop: Almacén Central</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>

        <div className="rounded-xl border bg-white shadow-sm">
          <div className="border-b px-6 py-4">
            <h2 className="font-semibold text-slate-900">Recent AI Logs</h2>
          </div>
          <div className="p-6">
            <div className="space-y-4">
              {[1, 2, 3].map((i) => (
                <div key={i} className="flex items-start gap-3 border-b pb-4 last:border-0 last:pb-0">
                  <div className="h-8 w-8 rounded-full bg-purple-100 flex items-center justify-center flex-shrink-0">
                    <Bot className="h-4 w-4 text-purple-600" />
                  </div>
                  <div>
                    <p className="text-sm text-slate-600">
                      <span className="font-medium text-slate-900">AI Assistant</span> responded to 
                      <span className="font-medium text-slate-900"> Chofer Juan</span>:
                    </p>
                    <p className="mt-1 text-sm italic text-slate-500">
                      "Entendido Juan, he registrado el retraso de 15 min en la entrega #452..."
                    </p>
                    <p className="mt-1 text-[10px] text-slate-400">2 minutes ago via Telegram</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
