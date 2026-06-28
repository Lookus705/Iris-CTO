"use client";

import { useState } from "react";
import { History, MessageSquare, Terminal, Search, Filter } from "lucide-react";
import { cn } from "@/lib/utils";

const actionLogs = [
  { id: 1, action: "Route Started", user: "Carlos Mendez", target: "RT-101", time: "2024-06-22 10:05", status: "Success" },
  { id: 2, action: "Incident Resolved", user: "Ana Garcia", target: "INC-502", time: "2024-06-22 11:20", status: "Success" },
  { id: 3, action: "Approval Declined", user: "Gerente Boss", target: "APP-101", time: "2024-06-22 11:35", status: "Success" },
];

const conversationLogs = [
  { id: 1, user: "Juan Perez", role: "Chofer", message: "Hola, ¿puedo empezar la ruta RT-102?", response: "Hola Juan, sí, tienes permiso. Ruta RT-102 iniciada.", time: "10:15 AM" },
  { id: 2, user: "Lucia Fernandez", role: "Sales", message: "¿Cuál es el estatus del pedido ORD-7281?", response: "El pedido ORD-7281 fue entregado hoy a las 9:30 AM.", time: "10:45 AM" },
];

export default function LogsPage() {
  const [activeTab, setActiveTab] = useState<"actions" | "conversations">("actions");

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Audit Logs</h1>
          <p className="text-slate-500">Complete history of system actions and AI conversations.</p>
        </div>
      </div>

      <div className="flex items-center gap-4 border-b pb-px">
        <button
          onClick={() => setActiveTab("actions")}
          className={cn(
            "flex items-center gap-2 border-b-2 px-4 py-2 text-sm font-medium transition-colors",
            activeTab === "actions"
              ? "border-blue-600 text-blue-600"
              : "border-transparent text-slate-500 hover:text-slate-700"
          )}
        >
          <Terminal className="h-4 w-4" />
          Action Logs
        </button>
        <button
          onClick={() => setActiveTab("conversations")}
          className={cn(
            "flex items-center gap-2 border-b-2 px-4 py-2 text-sm font-medium transition-colors",
            activeTab === "conversations"
              ? "border-blue-600 text-blue-600"
              : "border-transparent text-slate-500 hover:text-slate-700"
          )}
        >
          <MessageSquare className="h-4 w-4" />
          AI Conversations
        </button>
      </div>

      <div className="flex items-center gap-4">
        <div className="flex flex-1 items-center gap-3 rounded-lg border bg-white px-3 py-2 text-slate-500 shadow-sm">
          <Search className="h-4 w-4" />
          <input type="text" placeholder="Search logs..." className="bg-transparent text-sm outline-none w-full" />
        </div>
        <button className="flex items-center gap-2 rounded-lg border bg-white px-4 py-2 text-sm font-medium text-slate-700 shadow-sm hover:bg-slate-50">
          <Filter className="h-4 w-4" />
          Filter by Role
        </button>
      </div>

      <div className="overflow-hidden rounded-xl border bg-white shadow-sm">
        {activeTab === "actions" ? (
          <table className="w-full text-left">
            <thead className="border-b bg-slate-50 text-xs font-semibold uppercase text-slate-500">
              <tr>
                <th className="px-6 py-4">Action</th>
                <th className="px-6 py-4">User</th>
                <th className="px-6 py-4">Target</th>
                <th className="px-6 py-4">Timestamp</th>
                <th className="px-6 py-4">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y text-sm text-slate-600">
              {actionLogs.map((log) => (
                <tr key={log.id} className="hover:bg-slate-50">
                  <td className="px-6 py-4 font-medium text-slate-900">{log.action}</td>
                  <td className="px-6 py-4">{log.user}</td>
                  <td className="px-6 py-4 font-mono text-xs">{log.target}</td>
                  <td className="px-6 py-4">{log.time}</td>
                  <td className="px-6 py-4 text-emerald-600 font-medium">{log.status}</td>
                </tr>
              ))}
            </tbody>
          </table>
        ) : (
          <div className="divide-y">
            {conversationLogs.map((log) => (
              <div key={log.id} className="p-6 hover:bg-slate-50 space-y-4">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-3">
                    <div className="h-8 w-8 rounded-full bg-slate-100 flex items-center justify-center text-xs font-bold text-slate-600">
                      {log.user[0]}
                    </div>
                    <div>
                      <p className="text-sm font-bold text-slate-900">{log.user}</p>
                      <p className="text-[10px] text-slate-500 uppercase">{log.role} • WhatsApp</p>
                    </div>
                  </div>
                  <span className="text-xs text-slate-400">{log.time}</span>
                </div>
                <div className="space-y-2 pl-11">
                  <p className="text-sm text-slate-700 bg-slate-50 p-3 rounded-lg border border-slate-100">
                    <span className="font-bold text-xs uppercase text-slate-400 block mb-1">User</span>
                    {log.message}
                  </p>
                  <p className="text-sm text-slate-700 bg-blue-50 p-3 rounded-lg border border-blue-100">
                    <span className="font-bold text-xs uppercase text-blue-400 block mb-1">AI Assistant</span>
                    {log.response}
                  </p>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
