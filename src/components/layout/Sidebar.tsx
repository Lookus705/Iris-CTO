"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { cn } from "@/lib/utils";
import {
  LayoutDashboard,
  Users,
  ShieldCheck,
  Key,
  Bot,
  Truck,
  Map,
  AlertTriangle,
  CheckCircle,
  Briefcase,
  History,
  Settings,
} from "lucide-react";

const navigation = [
  { name: "Dashboard", href: "/dashboard", icon: LayoutDashboard },
  { name: "Users", href: "/users", icon: Users },
  { name: "Roles", href: "/roles", icon: ShieldCheck },
  { name: "Permissions", href: "/permissions", icon: Key },
  { name: "AI Settings", href: "/ai-settings", icon: Bot },
  { name: "Deliveries", href: "/deliveries", icon: Truck },
  { name: "Routes", href: "/routes", icon: Map },
  { name: "Incidents", href: "/incidents", icon: AlertTriangle },
  { name: "Approvals", href: "/approvals", icon: CheckCircle },
  { name: "Customers", href: "/customers", icon: Briefcase },
  { name: "Logs", href: "/logs", icon: History },
  { name: "Settings", href: "/settings", icon: Settings },
];

export default function Sidebar() {
  const pathname = usePathname();

  return (
    <div className="flex h-full w-64 flex-col bg-slate-900 text-white">
      <div className="flex h-16 items-center justify-center border-b border-slate-800">
        <span className="text-2xl font-bold tracking-tight text-blue-400">IRIS</span>
      </div>
      <nav className="flex-1 overflow-y-auto p-4 space-y-1">
        {navigation.map((item) => {
          const isActive = pathname === item.href;
          return (
            <Link
              key={item.name}
              href={item.href}
              className={cn(
                "flex items-center gap-3 rounded-lg px-3 py-2 text-sm font-medium transition-colors",
                isActive
                  ? "bg-blue-600 text-white"
                  : "text-slate-400 hover:bg-slate-800 hover:text-white"
              )}
            >
              <item.icon className="h-5 w-5" />
              {item.name}
            </Link>
          );
        })}
      </nav>
    </div>
  );
}
