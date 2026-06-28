import { Check, X, User, Clock, FileText } from "lucide-react";

const approvals = [
  { id: "APP-101", requester: "Chofer Carlos", type: "Delivery Refusal", details: "Client refused delivery ORD-7282 due to damage.", time: "5 mins ago", status: "Pending" },
  { id: "APP-102", requester: "Supervisor Ana", type: "Route Override", details: "Add emergency stop to RT-101 for pick-up.", time: "20 mins ago", status: "Pending" },
  { id: "APP-103", requester: "Ventas Lucia", type: "Credit Increase", details: "Increase credit limit for 'Supermercados Nacional'.", time: "1 hour ago", status: "Approved" },
];

export default function ApprovalsPage() {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Pending Approvals</h1>
        <p className="text-slate-500">Authorize or decline requests from the field team.</p>
      </div>

      <div className="grid grid-cols-1 gap-6">
        {approvals.map((app) => (
          <div key={app.id} className="rounded-xl border bg-white p-6 shadow-sm">
            <div className="flex flex-wrap items-start justify-between gap-6">
              <div className="flex-1 space-y-4">
                <div className="flex items-center gap-3">
                  <div className="h-10 w-10 rounded-full bg-blue-50 flex items-center justify-center">
                    <FileText className="h-5 w-5 text-blue-600" />
                  </div>
                  <div>
                    <h3 className="font-bold text-slate-900">{app.type}</h3>
                    <div className="flex items-center gap-2 text-xs text-slate-500">
                      <span className="flex items-center gap-1"><User className="h-3 w-3" /> {app.requester}</span>
                      <span className="flex items-center gap-1"><Clock className="h-3 w-3" /> {app.time}</span>
                    </div>
                  </div>
                </div>
                <p className="text-sm text-slate-600 bg-slate-50 p-4 rounded-lg border border-slate-100 italic">
                  "{app.details}"
                </p>
              </div>
              <div className="flex items-center gap-3">
                {app.status === "Pending" ? (
                  <>
                    <button className="flex items-center gap-2 rounded-lg bg-emerald-600 px-4 py-2 text-sm font-medium text-white hover:bg-emerald-700">
                      <Check className="h-4 w-4" />
                      Approve
                    </button>
                    <button className="flex items-center gap-2 rounded-lg border bg-white px-4 py-2 text-sm font-medium text-red-600 hover:bg-red-50">
                      <X className="h-4 w-4" />
                      Decline
                    </button>
                  </>
                ) : (
                  <span className="inline-flex items-center rounded-full bg-emerald-50 px-3 py-1 text-xs font-medium text-emerald-700">
                    <Check className="mr-1 h-3 w-3" />
                    {app.status}
                  </span>
                )}
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
