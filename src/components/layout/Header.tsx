import { Bell, Search, User } from "lucide-react";

export default function Header() {
  return (
    <header className="flex h-16 items-center justify-between border-b bg-white px-8">
      <div className="flex w-96 items-center gap-3 rounded-md bg-slate-100 px-3 py-2 text-slate-500">
        <Search className="h-4 w-4" />
        <input
          type="text"
          placeholder="Search..."
          className="bg-transparent text-sm outline-none w-full"
        />
      </div>
      <div className="flex items-center gap-6">
        <button className="relative text-slate-500 hover:text-slate-700">
          <Bell className="h-5 w-5" />
          <span className="absolute -top-1 -right-1 flex h-4 w-4 items-center justify-center rounded-full bg-red-500 text-[10px] text-white">
            3
          </span>
        </button>
        <div className="flex items-center gap-3">
          <div className="text-right">
            <p className="text-sm font-medium text-slate-900">John Doe</p>
            <p className="text-xs text-slate-500">Administrator</p>
          </div>
          <div className="flex h-8 w-8 items-center justify-center rounded-full bg-slate-200 text-slate-600">
            <User className="h-5 w-5" />
          </div>
        </div>
      </div>
    </header>
  );
}
