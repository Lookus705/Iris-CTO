import { Map, Truck, User, Navigation } from "lucide-react";

const routes = [
  { id: "RT-101", driver: "Carlos Mendez", vehicle: "Truck-01 (L62534)", progress: 65, stops: 12, completed: 8, status: "Active" },
  { id: "RT-102", driver: "Juan Perez", vehicle: "Van-04 (M92831)", progress: 20, stops: 25, completed: 5, status: "Active" },
  { id: "RT-103", driver: "Pedro Ruiz", vehicle: "Truck-02 (L62535)", progress: 0, stops: 10, completed: 0, status: "Scheduled" },
  { id: "RT-104", driver: "Jose Santos", vehicle: "Van-02 (M92829)", progress: 100, stops: 15, completed: 15, status: "Completed" },
];

export default function RoutesPage() {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Active Routes</h1>
        <p className="text-slate-500">Monitor vehicle routes and delivery progress in real-time.</p>
      </div>

      <div className="grid grid-cols-1 gap-6">
        {routes.map((route) => (
          <div key={route.id} className="rounded-xl border bg-white p-6 shadow-sm">
            <div className="flex flex-wrap items-center justify-between gap-4">
              <div className="flex items-center gap-4">
                <div className="h-12 w-12 rounded-full bg-slate-100 flex items-center justify-center">
                  <Map className="h-6 w-6 text-slate-600" />
                </div>
                <div>
                  <h3 className="text-lg font-bold text-slate-900">{route.id}</h3>
                  <div className="flex items-center gap-3 text-sm text-slate-500">
                    <span className="flex items-center gap-1"><User className="h-3.5 w-3.5" /> {route.driver}</span>
                    <span className="flex items-center gap-1"><Truck className="h-3.5 w-3.5" /> {route.vehicle}</span>
                  </div>
                </div>
              </div>
              <div className="flex items-center gap-6">
                <div className="text-right">
                  <p className="text-xs font-medium text-slate-500 uppercase">Stops</p>
                  <p className="text-sm font-bold text-slate-900">{route.completed} / {route.stops}</p>
                </div>
                <div className="w-32 h-2 bg-slate-100 rounded-full overflow-hidden">
                  <div className="h-full bg-blue-600" style={{ width: `${route.progress}%` }} />
                </div>
                <span className={`inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-medium ${
                  route.status === "Active" ? "bg-blue-50 text-blue-700" :
                  route.status === "Completed" ? "bg-emerald-50 text-emerald-700" :
                  "bg-slate-100 text-slate-600"
                }`}>
                  {route.status}
                </span>
                <button className="rounded-lg border px-3 py-1.5 text-xs font-medium text-slate-700 hover:bg-slate-50">
                  Track Live
                </button>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
