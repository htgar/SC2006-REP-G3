import React, { useState } from 'react';
import { useAuth } from '../contexts/AuthContext';
import { authService } from '../services';
import { Separator } from '../components/ui/separator';
import { Switch } from '../components/ui/switch';
import { toast } from 'sonner';
import { motion } from 'motion/react';

const PLANNING_AREAS = [
  'Ang Mo Kio','Bedok','Bishan','Bukit Batok','Bukit Merah','Bukit Panjang','Bukit Timah',
  'Central Area','Choa Chu Kang','Clementi','Geylang','Hougang','Jurong East','Jurong West',
  'Kallang','Marine Parade','Novena','Pasir Ris','Punggol','Queenstown','Sembawang',
  'Sengkang','Serangoon','Tampines','Toa Payoh','Woodlands','Yishun',
];

export default function SettingsPage() {
  const { user, updateUser } = useAuth();
  const [form, setForm] = useState({ name: user?.name || '', planningArea: user?.neighbourhood || '' });
  const [privacy, setPrivacy] = useState({
    profileVisibility: user?.profileVisibility || 'PUBLIC',
    messagePermission: user?.messagePermission || 'EVERYONE',
    locationSharingEnabled: user?.locationSharingEnabled ?? true,
  });
  const [saving, setSaving] = useState(false);

  const handleSaveProfile = async () => {
    setSaving(true);
    try {
      const updated = await authService.updateProfile({ name: form.name, neighbourhood: form.planningArea });
      updateUser(updated);
      toast.success('Profile updated!');
    } catch { toast.error('Failed to save profile.'); } finally { setSaving(false); }
  };

  const handleSavePrivacy = async () => {
    setSaving(true);
    try {
      const updated = await authService.updatePrivacy(privacy);
      updateUser(updated);
      toast.success('Privacy settings updated!');
    } catch { toast.error('Failed to save settings.'); } finally { setSaving(false); }
  };

  const Card = ({ title, subtitle, children }: any) => (
    <motion.div initial={{ opacity: 0, y: 16 }} animate={{ opacity: 1, y: 0 }}
      className="bg-white rounded-2xl p-6 space-y-5">
      <div>
        <h3 className="text-base font-semibold">{title}</h3>
        {subtitle && <p className="text-sm text-gray-500 mt-0.5">{subtitle}</p>}
      </div>
      <Separator />
      {children}
    </motion.div>
  );

  return (
    <div className="bg-[#f5f5f7] min-h-screen">
      <div className="max-w-2xl mx-auto p-4 md:p-6 space-y-5">
        <div>
          <h1 className="text-2xl font-bold">Settings</h1>
          <p className="text-sm text-gray-500 mt-0.5">Manage your account and preferences</p>
        </div>

        <Card title="Profile Information" subtitle="Update your personal details">
          <div className="flex items-center gap-4 mb-4">
            <img src={user?.avatar} alt={user?.name}
              className="w-16 h-16 rounded-full object-cover border-2 border-[#5661f6]/30"
              onError={e => { (e.target as HTMLImageElement).src = `https://ui-avatars.com/api/?name=${user?.name || 'U'}&size=100&background=5661f6&color=fff`; }} />
            <div>
              <p className="font-semibold">{user?.name}</p>
              <p className="text-sm text-gray-500">{user?.email}</p>
              <span className={`text-xs px-2 py-0.5 rounded-full mt-1 inline-block ${user?.isOrganiser ? 'bg-[#5661f6]/10 text-[#5661f6]' : 'bg-green-100 text-green-700'}`}>
                {user?.isOrganiser ? 'Organiser' : 'Participant'}
              </span>
            </div>
          </div>
          <div className="space-y-3">
            <div>
              <label className="text-sm font-medium text-gray-700 mb-1 block">Full Name</label>
              <input value={form.name} onChange={e => setForm(f => ({ ...f, name: e.target.value }))}
                className="w-full h-10 px-3 bg-gray-50 border border-gray-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-[#5661f6]/20" />
            </div>
            <div>
              <label className="text-sm font-medium text-gray-700 mb-1 block">Planning Area</label>
              <select value={form.planningArea} onChange={e => setForm(f => ({ ...f, planningArea: e.target.value }))}
                className="w-full h-10 px-3 bg-gray-50 border border-gray-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-[#5661f6]/20">
                {PLANNING_AREAS.map(a => <option key={a} value={a}>{a}</option>)}
              </select>
            </div>
            <button onClick={handleSaveProfile} disabled={saving}
              className="w-full py-2.5 bg-[#5661f6] hover:bg-[#4551e6] text-white rounded-xl text-sm font-medium transition-colors disabled:opacity-60">
              {saving ? 'Saving…' : 'Save Profile'}
            </button>
          </div>
        </Card>

        <Card title="Privacy" subtitle="Control how your information is shared">
          {[
            {
              label: 'Location Sharing', sublabel: 'Show your planning area to interested neighbours',
              value: privacy.locationSharingEnabled,
              onChange: (v: boolean) => setPrivacy(p => ({ ...p, locationSharingEnabled: v })),
            },
            {
              label: 'Profile Visibility', sublabel: 'Show profile to other users',
              value: privacy.profileVisibility !== 'PRIVATE',
              onChange: (v: boolean) => setPrivacy(p => ({ ...p, profileVisibility: v ? 'PUBLIC' : 'PRIVATE' })),
            },
            {
              label: 'Message Permissions', sublabel: 'Allow anyone to message you',
              value: privacy.messagePermission === 'EVERYONE',
              onChange: (v: boolean) => setPrivacy(p => ({ ...p, messagePermission: v ? 'EVERYONE' : 'CONNECTIONS_ONLY' })),
            },
          ].map(({ label, sublabel, value, onChange }, i, arr) => (
            <React.Fragment key={label}>
              <div className="flex items-center justify-between">
                <div>
                  <p className="text-sm font-medium">{label}</p>
                  <p className="text-xs text-gray-500 mt-0.5">{sublabel}</p>
                </div>
                <Switch checked={value} onCheckedChange={onChange} />
              </div>
              {i < arr.length - 1 && <Separator />}
            </React.Fragment>
          ))}
          <button onClick={handleSavePrivacy} disabled={saving}
            className="w-full py-2.5 bg-[#5661f6] hover:bg-[#4551e6] text-white rounded-xl text-sm font-medium transition-colors disabled:opacity-60 mt-2">
            {saving ? 'Saving…' : 'Save Privacy Settings'}
          </button>
        </Card>

        <Card title="Account" subtitle="Account information">
          <div className="text-sm text-gray-600 space-y-1">
            <p><span className="font-medium">Email:</span> {user?.email}</p>
            <p><span className="font-medium">Role:</span> {user?.isOrganiser ? 'Organiser' : 'Participant'}</p>
            <p className="text-xs text-gray-400 mt-2">To change your email or role, please contact support.</p>
          </div>
        </Card>
      </div>
    </div>
  );
}
