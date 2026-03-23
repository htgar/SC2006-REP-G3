import React, { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { ArrowLeft } from 'lucide-react';
import { activityService } from '../services';
import { Activity } from '../types';
import { toast } from 'sonner';

const CATEGORIES = ['SPORTS','ARTS','CULTURE','FOOD','WELLNESS','EDUCATION','FAMILY','OTHER'];

export default function EditActivityPage() {
  const { activityId } = useParams<{ activityId: string }>();
  const navigate = useNavigate();
  const [activity, setActivity] = useState<Activity | null>(null);
  const [form, setForm] = useState({ title: '', description: '', category: 'SPORTS', address: '', externalLink: '', startTime: '', endTime: '' });
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    if (!activityId) return;
    activityService.getById(activityId).then(a => {
      setActivity(a);
      // Convert date + time back to datetime-local format
      const toLocal = (d: string, t: string) => d + 'T' + t;
      setForm({
        title: a.title, description: a.description,
        category: a.category.toUpperCase(),
        address: a.location, externalLink: a.externalLink || '',
        startTime: toLocal(a.date, a.startTime),
        endTime: toLocal(a.date, a.endTime),
      });
    }).catch(() => navigate('/activity/organiser'));
  }, [activityId]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!activityId) return;
    setSaving(true);
    try {
      await activityService.update(activityId, {
        title: form.title, description: form.description,
        category: form.category, address: form.address,
        externalLink: form.externalLink || undefined,
        startTime: new Date(form.startTime).toISOString(),
        endTime: new Date(form.endTime).toISOString(),
      });
      toast.success('Activity updated!');
      navigate(`/activities/${activityId}`);
    } catch (err: any) {
      toast.error(err.response?.data?.message || 'Failed to update activity');
    } finally { setSaving(false); }
  };

  const inputClass = "w-full h-10 px-3 bg-gray-50 border border-gray-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-[#5661f6]/20";

  if (!activity) return <div className="flex justify-center items-center h-64"><div className="w-8 h-8 border-4 border-[#5661f6] border-t-transparent rounded-full animate-spin" /></div>;

  return (
    <div className="bg-[#f5f5f7] min-h-screen">
      <div className="max-w-2xl mx-auto p-4 md:p-6">
        <button onClick={() => navigate(-1)} className="flex items-center gap-2 text-sm text-gray-600 hover:text-gray-900 mb-5">
          <ArrowLeft className="h-4 w-4" /> Back
        </button>
        <h1 className="text-2xl font-bold mb-1">Edit Activity</h1>
        <p className="text-gray-500 text-sm mb-6">Update your activity details</p>

        <form onSubmit={handleSubmit} className="bg-white rounded-2xl p-6 space-y-5">
          {[
            { label: 'Activity Name', field: 'title', type: 'text', placeholder: 'Activity name' },
            { label: 'Address', field: 'address', type: 'text', placeholder: 'Full address, Singapore' },
            { label: 'External URL', field: 'externalLink', type: 'url', placeholder: 'https://...' },
          ].map(({ label, field, type, placeholder }) => (
            <div key={field}>
              <label className="text-sm font-medium text-gray-700 mb-1.5 block">{label}</label>
              <input type={type} required={field !== 'externalLink'} value={(form as any)[field]}
                onChange={e => setForm(f => ({ ...f, [field]: e.target.value }))}
                placeholder={placeholder} className={inputClass} />
            </div>
          ))}
          <div>
            <label className="text-sm font-medium text-gray-700 mb-1.5 block">Description</label>
            <textarea required value={form.description} onChange={e => setForm(f => ({ ...f, description: e.target.value }))}
              rows={4} className={`${inputClass} h-auto py-2.5 resize-none`} />
          </div>
          <div>
            <label className="text-sm font-medium text-gray-700 mb-1.5 block">Category</label>
            <select value={form.category} onChange={e => setForm(f => ({ ...f, category: e.target.value }))} className={inputClass}>
              {CATEGORIES.map(c => <option key={c} value={c}>{c.charAt(0) + c.slice(1).toLowerCase()}</option>)}
            </select>
          </div>
          <div className="grid grid-cols-2 gap-3">
            {[['startTime','Start'], ['endTime','End']].map(([field, lbl]) => (
              <div key={field}>
                <label className="text-sm font-medium text-gray-700 mb-1.5 block">{lbl} Date & Time</label>
                <input type="datetime-local" value={(form as any)[field]}
                  onChange={e => setForm(f => ({ ...f, [field]: e.target.value }))} className={inputClass} />
              </div>
            ))}
          </div>
          <div className="flex gap-3 pt-2">
            <button type="button" onClick={() => navigate(-1)} className="flex-1 py-3 border border-gray-200 rounded-xl text-sm font-medium text-gray-700 hover:bg-gray-50">Cancel</button>
            <button type="submit" disabled={saving} className="flex-1 py-3 bg-[#5661f6] text-white rounded-xl text-sm font-semibold hover:bg-[#4551e6] disabled:opacity-60">
              {saving ? 'Saving…' : 'Save Changes'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
