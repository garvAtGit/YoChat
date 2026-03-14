"use client";

import React, { useState } from 'react';
import { login, signup } from '../services/dataService';

export default function Auth() {
  const [isLogin, setIsLogin] = useState(true);
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [username, setUsername] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    setLoading(true);
    try {
      if (isLogin) {
        await login(email, password);
      } else {
        if (!username) { setError('Username is required'); setLoading(false); return; }
        await signup(email, password, username);
      }
    } catch (err: any) {
      setError(err.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', minHeight: '100vh', width: '100%' }}>
      <div
        className="glass-panel"
        style={{ width: '100%', maxWidth: 400, padding: '2.5rem 2rem' }}
      >
        {/* Logo */}
        <div style={{ textAlign: 'center', marginBottom: '2rem', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 10 }}>
          <h1 style={{ fontFamily: 'Syne, sans-serif', fontWeight: 800, fontSize: '2rem', color: 'var(--accent-warm)' }}>
            YoChat
          </h1>
          <div style={{
            width: 10, height: 10, borderRadius: '50%',
            background: 'var(--accent-primary)',
            boxShadow: '0 0 14px rgba(255,209,220,0.9)',
            animation: 'logo-dot-pulse 2s ease-in-out infinite',
          }} />
        </div>

        <h2 style={{ textAlign: 'center', marginBottom: '2rem', fontSize: '1.3rem', fontFamily: 'Syne, sans-serif', color: 'var(--accent-warm)' }}>
          {isLogin ? 'Welcome back, diver.' : 'Enter the abyss.'}
        </h2>

        {error && (
          <div style={{ padding: '10px 14px', background: 'rgba(255,209,220,0.3)', border: '1px solid rgba(255,209,220,0.8)', color: 'var(--accent-warm)', borderRadius: 12, marginBottom: '1.5rem', fontSize: '0.88rem', textAlign: 'center' }}>
            {error}
          </div>
        )}

        <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: '1.2rem' }}>
          {!isLogin && (
            <input
              className="glass-input"
              type="text"
              placeholder="Choose a callsign (username)"
              value={username}
              onChange={(e) => setUsername(e.target.value)}
            />
          )}
          <input
            className="glass-input"
            type="email"
            placeholder="Email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
          />
          <input
            className="glass-input"
            type="password"
            placeholder="Password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            required
          />
          <button
            type="submit"
            className="glass-button"
            disabled={loading}
            style={{ marginTop: '0.5rem', width: '100%' }}
          >
            {loading ? 'Transmitting…' : (isLogin ? 'Dive In' : 'Launch Signal')}
          </button>
        </form>

        <div style={{ textAlign: 'center', marginTop: '1.8rem', fontSize: '0.88rem', color: 'var(--text-muted)' }}>
          {isLogin ? "New to the abyss? " : "Already have a signal? "}
          <span
            onClick={() => { setIsLogin(!isLogin); setError(null); }}
            style={{ color: 'var(--accent-primary)', fontWeight: 700, fontFamily: 'Syne, sans-serif' }}
          >
            {isLogin ? 'Sign Up' : 'Login'}
          </span>
        </div>
      </div>
    </div>
  );
}
