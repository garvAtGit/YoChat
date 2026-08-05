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
      setError(err.message || 'Authentication failed');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="auth-shell">
      <section className="auth-hero glass-panel auth-brand-column">
        <div>
          <div className="logo-row">
            <div className="brand-dot" />
            <span className="brand-title">YoChat</span>
          </div>
          <h1 className="hero-title">Connect<br />with absolute<br />clarity.</h1>
          <p className="hero-sub">A premium real-time chat experience with high-fidelity motion and secure clarity.</p>
        </div>

        <div className="hero-tag">Velvet Ember • Liquid Glass</div>
      </section>

      <section className="auth-form-wrap">
        <div className="glass-panel-elevated auth-card">
          <div className="mobile-heading">
            <div className="brand-dot" />
            <h1>YoChat</h1>
          </div>
          <h2 className="auth-heading">{isLogin ? 'Welcome back.' : 'Enter the abyss.'}</h2>

          {error && <div className="alert-error">{error}</div>}

          <form onSubmit={handleSubmit} className="auth-form">
            {!isLogin && (
              <div className="field-wrap">
                <label htmlFor="username">Callsign (Username)</label>
                <input id="username" className="glass-input" type="text" placeholder="Choose a callsign" value={username} onChange={(e) => setUsername(e.target.value)} />
              </div>
            )}

            <div className="field-wrap">
              <label htmlFor="email">Email Address</label>
              <input id="email" className="glass-input" type="email" placeholder="name@protocol.com" value={email} onChange={(e) => setEmail(e.target.value)} required />
            </div>

            <div className="field-wrap">
              <label htmlFor="password">Password</label>
              <input id="password" className="glass-input" type="password" placeholder="••••••••" value={password} onChange={(e) => setPassword(e.target.value)} required />
            </div>

            <button className="glass-button auth-submit" type="submit" disabled={loading}>{loading ? 'Transmitting…' : (isLogin ? 'Dive In' : 'Launch Signal')}</button>
          </form>

          <div className="auth-switch">
            {isLogin ? 'New to the abyss?' : 'Already have a signal?'}
            <button className="link-action" type="button" onClick={() => { setIsLogin(!isLogin); setError(null); }}>{isLogin ? 'Sign Up' : 'Login'}</button>
          </div>
        </div>
      </section>
    </div>
  );
}
