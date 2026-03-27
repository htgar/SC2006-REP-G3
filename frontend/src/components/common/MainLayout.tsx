/**
 * MainLayout — wraps the Figma AppLayout with real auth context
 */
import React, { useState } from 'react';
import { Link, useLocation, useNavigate, Outlet } from 'react-router-dom';
import { Home, Map, Calendar, MessageSquare, Settings, Bell, Search, Menu, X, Plus, Shield } from 'lucide-react';
import { useAuth } from '../../contexts/AuthContext';
import { useSocket } from '../../contexts/SocketContext';
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuLabel, DropdownMenuSeparator, DropdownMenuTrigger } from '../ui/dropdown-menu';
import { AnimatePresence, motion } from 'motion/react';

export default function MainLayout() {
  const location = useLocation();
  const navigate = useNavigate();
  const { user, logout } = useAuth();
  const { badges } = useSocket();
  const [isMobileSidebarOpen, setIsMobileSidebarOpen] = useState(false);
  const [searchQuery, setSearchQuery] = useState('');

  const navItems = [
    { path: '/home',         label: 'Home',     icon: Home },
    { path: '/explore',      label: 'Explore',  icon: Map },
    { path: '/activity',     label: 'Activity', icon: Calendar },
    { path: '/messages',     label: 'Messages', icon: MessageSquare, badge: badges.messages + badges.requests },
    { path: '/settings',     label: 'Settings', icon: Settings },
  ];

  const isActive = (path: string) =>
    location.pathname === path || location.pathname.startsWith(path + '/');

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    if (searchQuery.trim()) navigate(`/explore?search=${encodeURIComponent(searchQuery.trim())}`);
  };

  const handleLogout = async () => {
    await logout();
    navigate('/login');
  };

  const NavLinks = ({ onClick }: { onClick?: () => void }) => (
    <nav className="p-4 space-y-1">
      {navItems.map(({ path, label, icon: Icon, badge }) => {
        const active = isActive(path);
        return (
          <Link key={path} to={path} onClick={onClick}
            className={`flex items-center gap-3 px-4 py-3 rounded-xl transition-all text-sm font-medium ${
              active ? 'bg-[#5661f6] text-white shadow-lg shadow-[#5661f6]/30' : 'hover:bg-gray-100 text-gray-700'
            }`}
          >
            <Icon className="h-5 w-5 flex-shrink-0" />
            <span>{label}</span>
            {!!badge && badge > 0 && (
              <span className={`ml-auto px-2 py-0.5 rounded-full text-xs font-semibold ${
                active ? 'bg-white text-[#5661f6]' : 'bg-[#FF3D3D] text-white'
              }`}>{badge > 99 ? '99+' : badge}</span>
            )}
          </Link>
        );
      })}
    </nav>
  );

  return (
    <div className="min-h-screen bg-[#f5f5f7]">
      {/* Header */}
      <header className="sticky top-0 z-40 border-b bg-white shadow-sm">
        <div className="flex items-center justify-between h-16 px-4 md:px-6 gap-4">
          <div className="flex items-center gap-3">
            <button className="lg:hidden p-1" onClick={() => setIsMobileSidebarOpen(!isMobileSidebarOpen)}>
              {isMobileSidebarOpen ? <X className="h-6 w-6" /> : <Menu className="h-6 w-6" />}
            </button>
            <Link to="/home" className="text-[26px] font-bold" style={{
              background: 'linear-gradient(135deg, #5661f6, #7c85ff)',
              WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent',
            }}>GoJio</Link>
          </div>

          <form onSubmit={handleSearch} className="flex-1 max-w-xl hidden md:block">
            <div className="relative">
              <Search className="absolute left-4 top-1/2 -translate-y-1/2 h-4 w-4 text-gray-400" />
              <input type="search" placeholder="Search activities, places, events..."
                value={searchQuery} onChange={e => setSearchQuery(e.target.value)}
                className="w-full h-11 pl-11 pr-4 bg-[#f5f5f7] border-0 rounded-full text-sm focus:outline-none focus:ring-2 focus:ring-[#5661f6]/20"
              />
            </div>
          </form>

          <div className="flex items-center gap-2">
            <button onClick={() => navigate('/activity/create')}
              className="hidden md:flex items-center gap-1.5 h-9 px-4 bg-[#5661f6] hover:bg-[#4551e6] text-white text-sm font-medium rounded-full transition-colors">
              <Plus className="h-4 w-4" /><span>Create</span>
            </button>
            {user?.role === 'ADMIN' && (
              <button onClick={() => navigate('/admin/events')}
                className="hidden md:flex items-center gap-1.5 h-9 px-4 border border-[#5661f6]/30 text-[#5661f6] bg-white text-sm font-medium rounded-full hover:bg-[#5661f6]/5 transition-colors">
                <Shield className="h-4 w-4" /><span>Admin</span>
              </button>
            )}

            <button onClick={() => navigate('/notifications')} className="relative p-2 hover:bg-gray-100 rounded-full">
              <Bell className="h-5 w-5 text-gray-700" />
              {badges.notifications > 0 && (
                <span className="absolute top-1 right-1 h-4 w-4 flex items-center justify-center bg-[#FF3D3D] text-white text-[10px] rounded-full font-semibold">
                  {badges.notifications > 9 ? '9+' : badges.notifications}
                </span>
              )}
            </button>

            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <button className="hover:opacity-80 transition-opacity">
                  <img src={user?.avatar} alt={user?.name}
                    className="w-9 h-9 rounded-full object-cover border-2 border-[#5661f6]"
                    onError={e => { (e.target as HTMLImageElement).src = `https://ui-avatars.com/api/?name=${user?.name || 'U'}&background=5661f6&color=fff`; }}
                  />
                </button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="w-56">
                <DropdownMenuLabel>
                  <p className="font-semibold">{user?.name}</p>
                  <p className="text-xs text-gray-500 font-normal">{user?.email}</p>
                  <p className="text-xs text-gray-400 mt-0.5">📍 {user?.neighbourhood}</p>
                </DropdownMenuLabel>
                <DropdownMenuSeparator />
                <DropdownMenuItem onClick={() => navigate('/settings')}>Settings</DropdownMenuItem>
                <DropdownMenuSeparator />
                <DropdownMenuItem onClick={handleLogout} className="text-red-600">Logout</DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          </div>
        </div>

        {/* Mobile search */}
        <div className="md:hidden px-4 pb-3">
          <form onSubmit={handleSearch}>
            <div className="relative">
              <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-gray-400" />
              <input type="search" placeholder="Search activities..." value={searchQuery}
                onChange={e => setSearchQuery(e.target.value)}
                className="w-full h-9 pl-10 pr-4 bg-[#f5f5f7] border-0 rounded-full text-sm focus:outline-none"
              />
            </div>
          </form>
        </div>
      </header>

      <div className="flex">
        {/* Desktop sidebar */}
        <aside className="hidden lg:block w-56 bg-white min-h-[calc(100vh-4rem)] sticky top-16 border-r shrink-0">
          <NavLinks />
        </aside>

        {/* Mobile sidebar */}
        <AnimatePresence>
          {isMobileSidebarOpen && (
            <>
              <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}
                className="fixed inset-0 bg-black/50 z-40 lg:hidden"
                onClick={() => setIsMobileSidebarOpen(false)} />
              <motion.aside
                initial={{ x: -260 }} animate={{ x: 0 }} exit={{ x: -260 }}
                transition={{ type: 'tween', duration: 0.2 }}
                className="fixed left-0 top-16 bottom-0 w-56 bg-white border-r z-50 lg:hidden"
              >
                <NavLinks onClick={() => setIsMobileSidebarOpen(false)} />
              </motion.aside>
            </>
          )}
        </AnimatePresence>

        <main className="flex-1 min-h-[calc(100vh-4rem)] min-w-0">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
