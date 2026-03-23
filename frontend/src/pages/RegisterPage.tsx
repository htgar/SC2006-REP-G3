import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';

const PLANNING_AREAS = [
  'Ang Mo Kio','Bedok','Bishan','Bukit Batok','Bukit Merah','Bukit Panjang','Bukit Timah',
  'Central Area','Choa Chu Kang','Clementi','Geylang','Hougang','Jurong East','Jurong West',
  'Kallang','Marine Parade','Novena','Pasir Ris','Punggol','Queenstown','Sembawang',
  'Sengkang','Serangoon','Tampines','Toa Payoh','Woodlands','Yishun',
];

const CATEGORIES = ['SPORTS','ARTS','CULTURE','FOOD','WELLNESS','EDUCATION','FAMILY','OTHER'];

export default function RegisterPage() {
  const navigate = useNavigate();
  const { register } = useAuth();
  const [form, setForm] = useState({
    name: '', email: '', password: '', planningArea: '',
    role: 'PARTICIPANT' as 'PARTICIPANT' | 'ORGANISER',
    interestPreferences: [] as string[],
  });
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const toggleInterest = (cat: string) =>
    setForm(f => ({
      ...f,
      interestPreferences: f.interestPreferences.includes(cat)
        ? f.interestPreferences.filter(c => c !== cat)
        : [...f.interestPreferences, cat],
    }));

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!form.planningArea) { setError('Please select your planning area'); return; }
    setError(''); setLoading(true);
    try {
      await register(form);
      navigate('/home');
    } catch (err: any) {
      setError(err.response?.data?.message || 'Registration failed. Please try again.');
    } finally { setLoading(false); }
  };

  const input = "w-full h-[48px] bg-[#f7fbff] border border-[#d4d7e3] rounded-xl px-4 text-[16px] focus:outline-none focus:ring-2 focus:ring-[#5661f6]";

  return (
    <div className="bg-white min-h-screen flex">
      <div className="w-full lg:w-1/2 flex items-center justify-center p-8 overflow-y-auto">
        <div className="w-full max-w-[420px] space-y-8 py-6">
          <h1 className="text-[32px] font-semibold text-[#0c1421]">Get Started Today 🌟</h1>

          {error && (
            <div className="bg-red-50 border border-red-200 text-red-700 text-sm rounded-xl px-4 py-3">{error}</div>
          )}

          <form onSubmit={handleSubmit} className="space-y-4">
            <div className="space-y-1.5">
              <label className="text-[15px] text-[#0c1421]">Full Name</label>
              <input type="text" required placeholder="Enter your name" value={form.name}
                onChange={e => setForm(f => ({ ...f, name: e.target.value }))} className={input} />
            </div>
            <div className="space-y-1.5">
              <label className="text-[15px] text-[#0c1421]">Email</label>
              <input type="email" required placeholder="Example@email.com" value={form.email}
                onChange={e => setForm(f => ({ ...f, email: e.target.value }))} className={input} />
            </div>
            <div className="space-y-1.5">
              <label className="text-[15px] text-[#0c1421]">Password <span className="text-gray-400 text-xs">(8+ chars, uppercase, lowercase, number)</span></label>
              <input type="password" required placeholder="At least 8 characters" value={form.password}
                onChange={e => setForm(f => ({ ...f, password: e.target.value }))} className={input} />
            </div>
            <div className="space-y-1.5">
              <label className="text-[15px] text-[#0c1421]">Planning Area</label>
              <select required value={form.planningArea}
                onChange={e => setForm(f => ({ ...f, planningArea: e.target.value }))}
                className={`${input} appearance-none`}>
                <option value="">Select your area</option>
                {PLANNING_AREAS.map(a => <option key={a} value={a}>{a}</option>)}
              </select>
            </div>
            <div className="space-y-1.5">
              <label className="text-[15px] text-[#0c1421]">I want to</label>
              <div className="flex gap-3">
                {(['PARTICIPANT','ORGANISER'] as const).map(r => (
                  <button type="button" key={r}
                    onClick={() => setForm(f => ({ ...f, role: r }))}
                    className={`flex-1 py-2.5 rounded-xl text-sm font-medium border-2 transition-all ${
                      form.role === r ? 'border-[#5661f6] bg-[#5661f6]/5 text-[#5661f6]' : 'border-gray-200 text-gray-600'
                    }`}>
                    {r === 'PARTICIPANT' ? '🙋 Join Activities' : '🎪 Organise Events'}
                  </button>
                ))}
              </div>
            </div>
            <div className="space-y-2">
              <label className="text-[15px] text-[#0c1421]">Interests <span className="text-gray-400 text-xs">(optional)</span></label>
              <div className="flex flex-wrap gap-2">
                {CATEGORIES.map(cat => (
                  <button type="button" key={cat}
                    onClick={() => toggleInterest(cat)}
                    className={`px-3 py-1.5 rounded-full text-xs font-medium transition-all ${
                      form.interestPreferences.includes(cat)
                        ? 'bg-[#5661f6] text-white'
                        : 'bg-gray-100 text-gray-600 hover:bg-gray-200'
                    }`}>
                    {cat.charAt(0) + cat.slice(1).toLowerCase()}
                  </button>
                ))}
              </div>
            </div>
            <button type="submit" disabled={loading}
              className="w-full bg-[#5661f6] hover:bg-[#4551e6] disabled:opacity-60 text-white text-[18px] py-3.5 rounded-xl transition-colors font-medium mt-2">
              {loading ? 'Creating account…' : 'Register'}
            </button>
          </form>

          <div className="flex items-center gap-4">
            <div className="flex-1 h-px bg-[#CFDFE2]" />
            <span className="text-[#294957] text-sm">Or</span>
            <div className="flex-1 h-px bg-[#CFDFE2]" />
          </div>
          <p className="text-center text-[16px]">
            <span className="text-[#313957]">Have an account? </span>
            <Link to="/login" className="text-[#1e4ae9] hover:underline">Sign in</Link>
          </p>
        </div>
      </div>

      <div className="hidden lg:block lg:w-1/2 p-10">
        <div className="h-full rounded-[47px] overflow-hidden bg-gradient-to-br from-[#5661f6] to-[#7c85ff] flex items-center justify-center">
          <div className="text-center text-white px-8">
            <div className="text-[64px] font-bold mb-4">GoJio</div>
            <p className="text-xl text-white/80">Connect with neighbours who share your interests</p>
          </div>
        </div>
      </div>
    </div>
  );
}
