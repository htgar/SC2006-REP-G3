import React, { useState, useEffect, useRef } from 'react';
import { useParams, useNavigate, useLocation } from 'react-router-dom';
import { ArrowLeft, ImagePlus, X } from 'lucide-react';
import { activityService } from '../services';
import apiClient from '../services/api';
import { toast } from 'sonner';

const CATEGORIES = ['SPORTS','ARTS','CULTURE','FOOD','WELLNESS','EDUCATION','FAMILY','OTHER'];

export default function EditActivityPage() {
  const { activityId } = useParams<{ activityId: string }>();
  const navigate = useNavigate();
  const location = useLocation();
  const fromAdmin = location.state?.from === 'admin' || document.referrer.includes('/admin');
  const backPath = fromAdmin ? '/admin/events' : `/activities/${activityId}`;

  const [activity, setActivity] = useState<any | null>(null);
  const [form, setForm] = useState({ title: '', description: '', category: 'SPORTS', address: '', externalLink: '', startTime: '', endTime: '' });
  const [saving, setSaving] = useState(false);
  const [existingImages, setExistingImages] = useState<{ id: number; imageUrl: string }[]>([]);
  const [removedImageIds, setRemovedImageIds] = useState<number[]>([]);
  const [newImages, setNewImages] = useState<File[]>([]);
  const [newPreviews, setNewPreviews] = useState<string[]>([]);
  const fileInputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (!activityId) return;
    // Fetch raw so we get image IDs
    apiClient.get(`/activities/${activityId}`).then(res => {
      const a = res.data;
      setActivity(a);
      // Convert UTC ISO to SGT (UTC+8) for datetime-local input. Uses arithmetic
      // rather than Intl locale APIs to avoid platform-specific ICU data issues on Linux.
      const SGT_OFFSET = 8 * 60 * 60 * 1000;
      const toLocal = (iso: string) => iso
        ? new Date(new Date(iso).getTime() + SGT_OFFSET).toISOString().slice(0, 16)
        : '';
      setForm({
        title: a.title,
        description: a.description,
        category: a.category?.toUpperCase() || 'SPORTS',
        address: a.address || '',
        externalLink: a.externalLink || '',
        startTime: toLocal(a.startTime),
        endTime: toLocal(a.endTime),
      });
      setExistingImages((a.images || []).map((img: any) => ({ id: img.image_id ?? img.id, imageUrl: img.imageUrl ?? img.image_url })));
    }).catch(() => navigate('/activity'));
  }, [activityId]);

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files || []);
    const remaining = 4 - existingImages.length - newImages.length;
    const toAdd = files.slice(0, remaining);
    setNewImages(prev => [...prev, ...toAdd]);
    setNewPreviews(prev => [...prev, ...toAdd.map(f => URL.createObjectURL(f))]);
    e.target.value = '';
  };

  const removeExisting = (id: number) => {
    setExistingImages(prev => prev.filter(img => img.id !== id));
    setRemovedImageIds(prev => [...prev, id]);
  };

  const removeNew = (idx: number) => {
    URL.revokeObjectURL(newPreviews[idx]);
    setNewImages(prev => prev.filter((_, i) => i !== idx));
    setNewPreviews(prev => prev.filter((_, i) => i !== idx));
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!activityId) return;
    setSaving(true);
    try {
      await activityService.update(activityId, {
        title: form.title,
        description: form.description,
        category: form.category,
        address: form.address,
        externalLink: form.externalLink || undefined,
        startTime: new Date(form.startTime + '+08:00').toISOString(),
        endTime: new Date(form.endTime + '+08:00').toISOString(),
      });

      // Delete removed images
      await Promise.all(removedImageIds.map(id => activityService.deleteImage(activityId, id)));

      // Upload new images
      if (newImages.length > 0) await activityService.addImages(activityId, newImages);

      toast.success('Activity updated!');
      navigate(backPath, { replace: true });
    } catch (err: any) {
      toast.error(err.response?.data?.message || 'Failed to update activity');
    } finally { setSaving(false); }
  };

  const inputClass = "w-full h-10 px-3 bg-gray-50 border border-gray-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-[#5661f6]/20";
  const totalImages = existingImages.length + newImages.length;

  if (!activity) return <div className="flex justify-center items-center h-64"><div className="w-8 h-8 border-4 border-[#5661f6] border-t-transparent rounded-full animate-spin" /></div>;

  return (
    <div className="bg-[#f5f5f7] min-h-screen">
      <div className="max-w-2xl mx-auto p-4 md:p-6">
        <button onClick={() => navigate(backPath, { replace: true })} className="flex items-center gap-2 text-sm text-gray-600 hover:text-gray-900 mb-5">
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

          {/* Image management */}
          <div>
            <label className="text-sm font-medium text-gray-700 mb-2 block">
              Images <span className="text-gray-400 font-normal">({totalImages}/4)</span>
            </label>
            <div className="flex flex-wrap gap-3">
              {existingImages.map(img => (
                <div key={img.id} className="relative w-24 h-24 rounded-xl overflow-hidden border border-gray-200 group">
                  <img src={img.imageUrl} alt="" className="w-full h-full object-cover" />
                  <button type="button" onClick={() => removeExisting(img.id)}
                    className="absolute inset-0 bg-black/50 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center">
                    <X className="h-5 w-5 text-white" />
                  </button>
                </div>
              ))}
              {newPreviews.map((src, idx) => (
                <div key={idx} className="relative w-24 h-24 rounded-xl overflow-hidden border border-[#5661f6]/30 group">
                  <img src={src} alt="" className="w-full h-full object-cover" />
                  <button type="button" onClick={() => removeNew(idx)}
                    className="absolute inset-0 bg-black/50 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center">
                    <X className="h-5 w-5 text-white" />
                  </button>
                </div>
              ))}
              {totalImages < 4 && (
                <button type="button" onClick={() => fileInputRef.current?.click()}
                  className="w-24 h-24 rounded-xl border-2 border-dashed border-gray-300 flex flex-col items-center justify-center text-gray-400 hover:border-[#5661f6] hover:text-[#5661f6] transition-colors">
                  <ImagePlus className="h-5 w-5 mb-1" />
                  <span className="text-xs">Add</span>
                </button>
              )}
            </div>
            <input ref={fileInputRef} type="file" accept="image/jpeg,image/png,image/webp"
              multiple className="hidden" onChange={handleFileChange} />
            <p className="text-xs text-gray-400 mt-1.5">JPEG, PNG or WebP · max 5 MB each · up to 4 total</p>
          </div>

          <div className="flex gap-3 pt-2">
            <button type="button" onClick={() => navigate(backPath, { replace: true })} className="flex-1 py-3 border border-gray-200 rounded-xl text-sm font-medium text-gray-700 hover:bg-gray-50">Cancel</button>
            <button type="submit" disabled={saving} className="flex-1 py-3 bg-[#5661f6] text-white rounded-xl text-sm font-semibold hover:bg-[#4551e6] disabled:opacity-60">
              {saving ? 'Saving…' : 'Save Changes'}
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
