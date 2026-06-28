import { Bot, Save } from "lucide-react";

const roles = [
  { id: "gerente", name: "Gerente", personality: "Professional, concise, and focused on high-level metrics." },
  { id: "supervisor", name: "Supervisor", personality: "Operational, supportive, and focused on problem-solving." },
  { id: "chofer", name: "Chofer", personality: "Friendly, direct, and focused on route execution and safety." },
  { id: "almacen", name: "Almacén", personality: "Organized, precise, and focused on inventory and loading." },
];

export default function AISettingsPage() {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">AI Personality Settings</h1>
        <p className="text-slate-500">Customize how the AI assistant interacts with each role.</p>
      </div>

      <div className="space-y-6">
        {roles.map((role) => (
          <div key={role.id} className="rounded-xl border bg-white shadow-sm overflow-hidden">
            <div className="border-b bg-slate-50 px-6 py-4 flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Bot className="h-5 w-5 text-blue-600" />
                <h3 className="font-semibold text-slate-900">{role.name} Assistant</h3>
              </div>
              <button className="flex items-center gap-2 rounded-lg bg-blue-600 px-3 py-1.5 text-xs font-medium text-white hover:bg-blue-700">
                <Save className="h-3.5 w-3.5" />
                Save Changes
              </button>
            </div>
            <div className="p-6 space-y-4">
              <div>
                <label className="block text-sm font-medium text-slate-700 mb-1">System Prompt / Personality</label>
                <textarea
                  rows={4}
                  className="w-full rounded-lg border border-slate-300 p-3 text-sm focus:border-blue-500 focus:ring-1 focus:ring-blue-500 outline-none"
                  defaultValue={role.personality}
                />
              </div>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="block text-sm font-medium text-slate-700 mb-1">Tone</label>
                  <select className="w-full rounded-lg border border-slate-300 p-2 text-sm outline-none">
                    <option>Formal</option>
                    <option>Friendly</option>
                    <option>Technical</option>
                  </select>
                </div>
                <div>
                  <label className="block text-sm font-medium text-slate-700 mb-1">Response Detail</label>
                  <select className="w-full rounded-lg border border-slate-300 p-2 text-sm outline-none">
                    <option>Concise</option>
                    <option>Detailed</option>
                  </select>
                </div>
              </div>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
