import React, { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';

export default function LoginPage() {
  const navigate = useNavigate();
  const { login, verifyLoginOtp, resendLoginOtp } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [otpCode, setOtpCode] = useState('');
  const [challengeId, setChallengeId] = useState<string | null>(null);
  const [deliveryTarget, setDeliveryTarget] = useState('');
  const [resendIn, setResendIn] = useState(0);
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  const startResendTimer = (seconds: number) => {
    setResendIn(seconds);
    const timer = setInterval(() => {
      setResendIn(prev => {
        if (prev <= 1) {
          clearInterval(timer);
          return 0;
        }
        return prev - 1;
      });
    }, 1000);
  };

  const handlePasswordSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setLoading(true);
    try {
      const challenge = await login({ email, password });
      setChallengeId(challenge.challengeId);
      setDeliveryTarget(challenge.deliveryTarget);
      startResendTimer(challenge.resendAfterSeconds);
    } catch (err: any) {
      setError(err.response?.data?.message || 'Invalid email or password');
    } finally {
      setLoading(false);
    }
  };

  const handleOtpSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!challengeId) return;
    setError('');
    setLoading(true);
    try {
      await verifyLoginOtp({ challengeId, otpCode });
      navigate('/home');
    } catch (err: any) {
      setError(err.response?.data?.message || 'Invalid OTP code');
    } finally {
      setLoading(false);
    }
  };

  const handleResend = async () => {
    if (!challengeId || resendIn > 0) return;
    setError('');
    setLoading(true);
    try {
      const challenge = await resendLoginOtp(challengeId);
      setChallengeId(challenge.challengeId);
      setDeliveryTarget(challenge.deliveryTarget);
      startResendTimer(challenge.resendAfterSeconds);
    } catch (err: any) {
      setError(err.response?.data?.message || 'Failed to resend OTP');
    } finally {
      setLoading(false);
    }
  };

  const resetToPasswordStep = () => {
    setChallengeId(null);
    setOtpCode('');
    setError('');
  };

  return (
    <div className="bg-white min-h-screen flex">
      <div className="w-full lg:w-1/2 flex items-center justify-center p-8">
        <div className="w-full max-w-[388px] space-y-10">
          <h1 className="text-[36px] font-semibold text-[#0c1421]">
            {challengeId ? 'Enter OTP 🔐' : 'Welcome Back 👋'}
          </h1>

          {error && (
            <div className="bg-red-50 border border-red-200 text-red-700 text-sm rounded-xl px-4 py-3">
              {error}
            </div>
          )}

          {!challengeId ? (
            <form onSubmit={handlePasswordSubmit} className="space-y-5">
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
                {loading ? 'Sending OTP…' : 'Continue'}
              </button>
            </form>
          ) : (
            <form onSubmit={handleOtpSubmit} className="space-y-5">
              <p className="text-sm text-[#313957]">
                We sent a 6-digit verification code to <span className="font-medium">{deliveryTarget}</span>
              </p>
              <div className="space-y-1.5">
                <label className="text-[16px] text-[#0c1421]">OTP Code</label>
                <input
                  type="text"
                  value={otpCode}
                  onChange={e => setOtpCode(e.target.value.replace(/\D/g, '').slice(0, 6))}
                  required
                  inputMode="numeric"
                  maxLength={6}
                  placeholder="123456"
                  className="w-full h-[48px] bg-[#f7fbff] border border-[#d4d7e3] rounded-xl px-4 text-[20px] tracking-[0.3em] text-center font-semibold focus:outline-none focus:ring-2 focus:ring-[#5661f6]"
                />
              </div>
              <button type="submit" disabled={loading || otpCode.length !== 6}
                className="w-full bg-[#5661f6] hover:bg-[#4551e6] disabled:opacity-60 text-white text-[18px] py-3.5 rounded-xl transition-colors font-medium">
                {loading ? 'Verifying…' : 'Verify and Sign in'}
              </button>
              <div className="flex items-center justify-between text-sm">
                <button type="button" onClick={resetToPasswordStep} className="text-gray-500 hover:text-gray-700">
                  Back
                </button>
                <button
                  type="button"
                  onClick={handleResend}
                  disabled={loading || resendIn > 0}
                  className="text-[#1e4ae9] disabled:text-gray-400 hover:underline disabled:no-underline"
                >
                  {resendIn > 0 ? `Resend in ${resendIn}s` : 'Resend OTP'}
                </button>
              </div>
            </form>
          )}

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
