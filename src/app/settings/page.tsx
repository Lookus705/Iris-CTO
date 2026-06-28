import { Settings, Building, Globe, Shield, Bell } from "lucide-react";

export default function SettingsPage() {
  return (
    <div className="max-w-4xl space-y-8">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Tenant Settings</h1>
        <p className="text-slate-500">Manage your company profile and system preferences.</p>
      </div>

      <div className="space-y-6">
        <div className="rounded-xl border bg-white shadow-sm">
          <div className="border-b px-6 py-4">
            <h2 className="font-semibold text-slate-900 flex items-center gap-2">
              <Building className="h-4 w-4 text-slate-500" />
              Company Profile
            </h2>
          </div>
          <div className="p-6 grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-1">Company Name</label>
              <input type="text" className="w-full rounded-lg border border-slate-300 p-2 text-sm outline-none" defaultValue="Bellotas RD" />
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-1">Industry</label>
              <input type="text" className="w-full rounded-lg border border-slate-300 p-2 text-sm outline-none" defaultValue="Logistics & Distribution" />
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-1">Tax ID / RNC</label>
              <input type="text" className="w-full rounded-lg border border-slate-300 p-2 text-sm outline-none" defaultValue="1-31-00000-0" />
            </div>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-1">Primary Language</label>
              <select className="w-full rounded-lg border border-slate-300 p-2 text-sm outline-none">
                <option>Spanish (Dominican Republic)</option>
                <option>English</option>
              </select>
            </div>
          </div>
        </div>

        <div className="rounded-xl border bg-white shadow-sm">
          <div className="border-b px-6 py-4">
            <h2 className="font-semibold text-slate-900 flex items-center gap-2">
              <Globe className="h-4 w-4 text-slate-500" />
              Channels & Integrations
            </h2>
          </div>
          <div className="p-6 space-y-4">
            <div className="flex items-center justify-between p-4 border rounded-lg">
              <div className="flex items-center gap-3">
                <div className="h-10 w-10 bg-emerald-50 text-emerald-600 flex items-center justify-center rounded-full font-bold">W</div>
                <div>
                  <p className="text-sm font-bold text-slate-900">WhatsApp Business</p>
                  <p className="text-xs text-slate-500">Connected to +1 (809) 555-0001</p>
                </div>
              </div>
              <button className="text-sm font-medium text-blue-600">Configure</button>
            </div>
            <div className="flex items-center justify-between p-4 border rounded-lg">
              <div className="flex items-center gap-3">
                <div className="h-10 w-10 bg-blue-50 text-blue-600 flex items-center justify-center rounded-full font-bold">T</div>
                <div>
                  <p className="text-sm font-bold text-slate-900">Telegram Bot</p>
                  <p className="text-xs text-slate-500">Connected to @iris_logistics_bot</p>
                </div>
              </div>
              <button className="text-sm font-medium text-blue-600">Configure</button>
            </div>
          </div>
        </div>

        <div className="flex justify-end gap-3">
          <button className="rounded-lg border px-6 py-2 text-sm font-medium text-slate-700 hover:bg-slate-50">Cancel</button>
          <button className="rounded-lg bg-blue-600 px-6 py-2 text-sm font-medium text-white hover:bg-blue-700">Save Changes</button>
        </div>
      </div>
    </div>
  );
}
