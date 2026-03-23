import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';

export default function LoginPage() {
  const navigate = useNavigate();
  const { login } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      await login({ email, password });
      navigate('/home');
    } catch (err: any) {
      setError(err.response?.data?.message || 'Invalid email or password');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="bg-white min-h-screen flex">
      <div className="w-full lg:w-1/2 flex items-center justify-center p-8">
        <div className="w-full max-w-[388px] space-y-10">
          <h1 className="text-[36px] font-semibold text-[#0c1421]">Welcome Back 👋</h1>

          {error && (
            <div className="bg-red-50 border border-red-200 text-red-700 text-sm rounded-xl px-4 py-3">
              {error}
            </div>
          )}

          <form onSubmit={handleSubmit} className="space-y-5">
            <div className="space-y-1.5">
              <label className="text-[16px] text-[#0c1421]">Email</label>
              <input type="email" value={email} onChange={e => setEmail(e.target.value)} required
                placeholder="Example@email.com"
                className="w-full h-[48px] bg-[#f7fbff] border border-[#d4d7e3] rounded-xl px-4 text-[16px] focus:outline-none focus:ring-2 focus:ring-[#5661f6]" />
            </div>
            <div className="space-y-1.5">
              <label className="text-[16px] text-[#0c1421]">Password</label>
              <input type="password" value={password} onChange={e => setPassword(e.target.value)} required
                placeholder="At least 8 characters"
                className="w-full h-[48px] bg-[#f7fbff] border border-[#d4d7e3] rounded-xl px-4 text-[16px] focus:outline-none focus:ring-2 focus:ring-[#5661f6]" />
            </div>
            <button type="submit" disabled={loading}
              className="w-full bg-[#5661f6] hover:bg-[#4551e6] disabled:opacity-60 text-white text-[18px] py-3.5 rounded-xl transition-colors font-medium">
              {loading ? 'Signing in…' : 'Sign in'}
            </button>
          </form>

          <div className="flex items-center gap-4">
            <div className="flex-1 h-px bg-[#CFDFE2]" />
            <span className="text-[#294957] text-sm">Or</span>
            <div className="flex-1 h-px bg-[#CFDFE2]" />
          </div>

          <p className="text-center text-[17px]">
            <span className="text-[#313957]">Don't have an account? </span>
            <Link to="/register" className="text-[#1e4ae9] hover:underline">Sign up</Link>
          </p>
        </div>
      </div>

      <div className="hidden lg:block lg:w-1/2 p-10">
        <div className="h-full rounded-[47px] overflow-hidden bg-gradient-to-br from-[#5661f6] to-[#7c85ff] flex items-center justify-center">
          <div className="text-center text-white px-8">
            <div className="text-[64px] font-bold mb-4">GoJio</div>
            <p className="text-xl text-white/80">Discover activities and connect with neighbours in Singapore</p>
          </div>
        </div>
      </div>
    </div>
  );
}
