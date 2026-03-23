import React, { useState, useRef } from 'react';
import { useNavigate } from 'react-router-dom';
import { ArrowLeft, Upload, MapPin } from 'lucide-react';
import { activityService } from '../services';
import { ActivityMap } from '../components/activities/ActivityMap';
import { toast } from 'sonner';

const CATEGORIES = ['SPORTS','ARTS','CULTURE','FOOD','WELLNESS','EDUCATION','FAMILY','OTHER'];

export default function CreateActivityPage() {
  const navigate = useNavigate();
  const [form, setForm] = useState({
    title: '', description: '', category: 'SPORTS',
    address: '', externalLink: '', startTime: '', endTime: '',
  });
  const [picked, setPicked] = useState<{ lat: number; lng: number } | null>(null);
  const [images, setImages] = useState<File[]>([]);
  const [previews, setPreviews] = useState<string[]>([]);
  const [saving, setSaving] = useState(false);
  const fileRef = useRef<HTMLInputElement>(null);

  const handleMapClick = (lat: number, lng: number) => {
    setPicked({ lat, lng });
  };

  const handleImageChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files || []).slice(0, 4);
    setImages(files);
    setPreviews(prev => { prev.forEach(URL.revokeObjectURL); return files.map(f => URL.createObjectURL(f)); });
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!picked) { toast.error('Please click on the map to set the activity location'); return; }
    if (!form.startTime || !form.endTime) { toast.error('Please set start and end times'); return; }
    setSaving(true);
    try {
      const data = new FormData();
      data.append('title', form.title);
      data.append('description', form.description);
      data.append('category', form.category);
      data.append('address', form.address);
      data.append('latitude', String(picked.lat));
      data.append('longitude', String(picked.lng));
      data.append('startTime', new Date(form.startTime).toISOString());
      data.append('endTime', new Date(form.endTime).toISOString());
      if (form.externalLink) data.append('externalLink', form.externalLink);
      images.forEach(img => data.append('images', img));
      await activityService.create(data);
      toast.success('Activity published! 🎉');
      navigate('/activity/organiser');
    } catch (err: any) {
      toast.error(err.response?.data?.message || 'Failed to create activity');
    } finally { setSaving(false); }
  };

  const inp = "w-full h-10 px-3 bg-gray-50 border border-gray-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-[#5661f6]/20";
  const lbl = (t: string, req?: boolean) => (
    <label className="text-sm font-medium text-gray-700 mb-1.5 block">
      {t}{req && <span className="text-red-400 ml-0.5">*</span>}
    </label>
  );

  return (
    <div className="bg-[#f5f5f7] min-h-screen">
      <div className="max-w-5xl mx-auto p-4 md:p-6">
        <button onClick={() => navigate(-1)} className="flex items-center gap-2 text-sm text-gray-600 hover:text-gray-900 mb-5 transition-colors">
          <ArrowLeft className="h-4 w-4" /> Back
        </button>
        <h1 className="text-2xl font-bold mb-1">Create New Activity</h1>
        <p className="text-sm text-gray-500 mb-6">Post a community event for your neighbourhood</p>

        <form onSubmit={handleSubmit}>
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            {/* Left — details */}
            <div className="space-y-5">
              <div className="bg-white rounded-2xl p-5 space-y-4">
                <h3 className="text-xs font-semibold uppercase tracking-widest text-gray-400">Activity Details</h3>
                <div>{lbl('Activity Name', true)}<input required value={form.title} onChange={e => setForm(f=>({...f,title:e.target.value}))} placeholder="e.g. Pottery Workshop @ Hougang CC" className={inp}/></div>
                <div>{lbl('Description', true)}<textarea required value={form.description} onChange={e => setForm(f=>({...f,description:e.target.value}))} placeholder="What will participants do? What to bring? Who is it for?" rows={4} className={`${inp} h-auto py-2.5 resize-none`}/></div>
                <div>{lbl('Category', true)}
                  <select required value={form.category} onChange={e => setForm(f=>({...f,category:e.target.value}))} className={inp}>
                    {CATEGORIES.map(c=><option key={c} value={c}>{c[0]+c.slice(1).toLowerCase()}</option>)}
                  </select>
                </div>
                <div className="grid grid-cols-2 gap-3">
                  <div>{lbl('Start', true)}<input required type="datetime-local" value={form.startTime} onChange={e=>setForm(f=>({...f,startTime:e.target.value}))} className={inp}/></div>
                  <div>{lbl('End', true)}<input required type="datetime-local" value={form.endTime} onChange={e=>setForm(f=>({...f,endTime:e.target.value}))} className={inp}/></div>
                </div>
                <div>{lbl('External Registration URL')}
                  <input type="url" value={form.externalLink} onChange={e=>setForm(f=>({...f,externalLink:e.target.value}))} placeholder="https://example.com/register" className={inp}/>
                  <p className="text-xs text-gray-400 mt-1">Optional — must start with http:// or https://</p>
                </div>
              </div>

              <div className="bg-white rounded-2xl p-5 space-y-3">
                <h3 className="text-xs font-semibold uppercase tracking-widest text-gray-400">Activity Images</h3>
                <div onClick={()=>fileRef.current?.click()} className="border-2 border-dashed border-gray-200 rounded-xl p-6 text-center cursor-pointer hover:border-[#5661f6]/40 transition-colors">
                  <Upload className="h-7 w-7 text-gray-300 mx-auto mb-2"/>
                  <p className="text-sm text-gray-500">Click to upload images</p>
                  <p className="text-xs text-gray-400 mt-0.5">Max 5 MB each · Up to 4 images · JPG / PNG / WebP</p>
                </div>
                <input ref={fileRef} type="file" multiple accept="image/jpeg,image/png,image/webp" className="hidden" onChange={handleImageChange}/>
                {previews.length > 0 && (
                  <div className="grid grid-cols-2 gap-2">
                    {previews.map((src,i)=>(
                      <div key={i} className="relative h-28 rounded-xl overflow-hidden">
                        <img src={src} className="w-full h-full object-cover" alt=""/>
                        <button type="button" onClick={()=>{setImages(a=>a.filter((_,j)=>j!==i));setPreviews(p=>p.filter((_,j)=>j!==i));}}
                          className="absolute top-1 right-1 bg-black/60 text-white w-5 h-5 rounded-full text-xs flex items-center justify-center hover:bg-black/80">×</button>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>

            {/* Right — location + submit */}
            <div className="space-y-5">
              <div className="bg-white rounded-2xl p-5 space-y-3">
                <h3 className="text-xs font-semibold uppercase tracking-widest text-gray-400">Select Location</h3>
                <p className="text-xs text-gray-500">Click anywhere on the map to drop a pin and set the activity location</p>
                <div className="h-64 rounded-xl overflow-hidden ring-1 ring-gray-100">
                  <ActivityMap activities={[]} selectedActivity={null} onSelectActivity={()=>{}}
                    pickMode onMapClick={handleMapClick} pickedLatLng={picked}/>
                </div>
                {picked ? (
                  <div className="flex items-center gap-2 text-xs text-green-700 bg-green-50 rounded-lg px-3 py-2">
                    <MapPin className="h-3.5 w-3.5 flex-shrink-0"/>
                    <span>Location set: {picked.lat.toFixed(5)}, {picked.lng.toFixed(5)}</span>
                  </div>
                ) : (
                  <p className="text-xs text-amber-600 bg-amber-50 rounded-lg px-3 py-2">📍 Click the map above to set location</p>
                )}
                <div>{lbl('Address', true)}
                  <input required value={form.address} onChange={e=>setForm(f=>({...f,address:e.target.value}))} placeholder="Full address, Singapore 000000" className={inp}/>
                </div>
              </div>

              <div className="bg-white rounded-2xl p-4 text-xs text-gray-500 space-y-1.5">
                <p className="font-medium text-gray-700 mb-2">What happens after you publish:</p>
                <p>✅ Activity appears on the map immediately</p>
                <p>✅ Participants can discover it and express interest</p>
                <p>✅ Interested neighbours can connect and chat</p>
                <p>✅ You can track performance in Analytics</p>
              </div>

              <div className="flex gap-3">
                <button type="button" onClick={()=>navigate(-1)} className="flex-1 py-3 border border-gray-200 rounded-xl text-sm font-medium text-gray-700 hover:bg-gray-50 transition-colors">Cancel</button>
                <button type="submit" disabled={saving} className="flex-1 py-3 bg-[#5661f6] hover:bg-[#4551e6] text-white rounded-xl text-sm font-semibold transition-colors disabled:opacity-60">
                  {saving ? 'Publishing…' : 'Publish Activity'}
                </button>
              </div>
            </div>
          </div>
        </form>
      </div>
    </div>
  );
}
