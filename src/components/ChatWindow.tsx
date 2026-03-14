"use client";

import React, { useState, useEffect, useRef } from 'react';
import { useAuth } from '@/context/AuthContext';
import { subscribeToMessages, sendMessage } from '@/services/dataService';
import AvatarCanvas from '@/components/AvatarCanvas';

// Stagger-fade a timestamp string character by character
function StaggerTimestamp({ time }: { time: string }) {
  return (
    <span style={{ fontSize: '0.7rem', color: 'var(--text-muted)', marginTop: 4, display: 'block' }}>
      {[...time].map((ch, i) => (
        <span
          key={i}
          style={{
            animation: `char-dissolve 0.3s ease forwards`,
            animationDelay: `${i * 20}ms`,
            opacity: 0,
            display: 'inline-block',
          }}
        >
          {ch}
        </span>
      ))}
    </span>
  );
}

export default function ChatWindow({ activeChat, onBack }: { activeChat: any, onBack?: () => void }) {
  const { user } = useAuth();
  const [messages, setMessages] = useState<any[]>([]);
  const [inputText, setInputText] = useState('');
  const [optimisticMessages, setOptimisticMessages] = useState<any[]>([]);
  const [inputTyping, setInputTyping] = useState(false);
  const containerRef = useRef<HTMLDivElement>(null);

  const scrollToBottom = () => {
    if (containerRef.current)
      containerRef.current.scrollTop = containerRef.current.scrollHeight;
  };

  useEffect(() => {
    if (!activeChat) return;
    const unsub = subscribeToMessages(activeChat.id, (msgs: any) => {
      setMessages(msgs);
      setOptimisticMessages([]);
      setTimeout(scrollToBottom, 50);
    });
    return () => unsub();
  }, [activeChat]);

  useEffect(() => { scrollToBottom(); }, [messages, optimisticMessages]);

  const handleSend = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!inputText.trim() || !activeChat || !user) return;
    const text = inputText.trim();
    setInputText('');
    const temp = { id: `temp_${Date.now()}`, text, senderId: user.uid, isOptimistic: true, ts: new Date() };
    setOptimisticMessages((p) => [...p, temp]);
    try { await sendMessage(activeChat.id, text, user.uid); } catch (e) { console.error(e); }
  };

  if (!activeChat) {
    return (
      <div className="glass-panel" style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', flexDirection: 'column', gap: 16 }}>
        <div style={{ fontSize: '2rem' }}>🌊</div>
        <p style={{ color: 'var(--accent-warm)', fontFamily: 'DM Sans, sans-serif', textAlign: 'center', maxWidth: 220 }}>
          Select a connection from the sidebar to begin transmitting.
        </p>
      </div>
    );
  }

  const all = [...messages, ...optimisticMessages];
  const otherName = activeChat.otherUser?.username || activeChat.otherUser?.email || 'Unknown';

  return (
    <div className="glass-panel" style={{ flex: 1, position: 'relative', overflow: 'hidden' }}>
      {/* Header */}
      <div className="os-liquid-glass" style={{
        position: 'absolute', top: 0, left: 0, right: 0,
        padding: '16px 20px',
        borderBottom: '1px solid rgba(255,255,255,0.3)',
        display: 'flex', alignItems: 'center', gap: 14,
        zIndex: 10,
        boxShadow: '0 4px 12px rgba(46,52,64,0.04)',
      }}>
        {onBack && (
          <button onClick={onBack} className="mobile-back-button" aria-label="Go back">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
              <path d="M19 12H5" />
              <path d="M12 19l-7-7 7-7" />
            </svg>
          </button>
        )}
        <AvatarCanvas username={otherName} size={44} />
        <div>
          <h2 style={{ fontFamily: 'Syne, sans-serif', fontWeight: 800, fontSize: '1.05rem', color: 'var(--accent-warm)' }}>
            {otherName}
          </h2>
          <div style={{ fontSize: '0.72rem', color: 'var(--text-muted)', display: 'flex', alignItems: 'center', gap: 6 }}>
            <div className="online-dot" style={{ width: 6, height: 6 }} />
            Active
          </div>
        </div>
      </div>

      {/* Messages */}
      <div
        ref={containerRef}
        style={{
          position: 'absolute', inset: 0,
          overflowY: 'auto',
          padding: '90px 20px 90px 20px',
          display: 'flex',
          flexDirection: 'column',
          gap: '12px',
        }}
      >
        {all.map((msg: any) => {
          const isOwn = msg.senderId === user?.uid;
          const timeStr = msg.ts?.toDate ? msg.ts.toDate().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) : '';
          return (
            <div
              key={msg.id}
              className={msg.isOptimistic ? 'animate-bubble' : ''}
              style={{
                alignSelf: isOwn ? 'flex-end' : 'flex-start',
                maxWidth: '72%',
                opacity: msg.isOptimistic ? 0.85 : 1,
                willChange: 'transform, opacity',
              }}
            >
              {!isOwn && (
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 4 }}>
                  <AvatarCanvas username={otherName} size={24} />
                  <span style={{ fontSize: '0.75rem', color: 'var(--accent-warm)', fontFamily: 'Syne, sans-serif', fontWeight: 700 }}>
                    {otherName}
                  </span>
                </div>
              )}
              <div
                style={{
                  background: isOwn ? 'rgba(255, 209, 220, 0.3)' : 'rgba(255,255,255,0.3)',
                  padding: '12px 20px',
                  borderRadius: isOwn ? '20px 20px 4px 20px' : '20px 20px 20px 4px',
                  border: isOwn
                    ? '1px solid rgba(255,255,255,0.5)'
                    : '1px solid rgba(255,255,255,0.7)',
                  borderTopColor: 'rgba(255,255,255,0.9)',
                  borderLeftColor: 'rgba(255,255,255,0.7)',
                  boxShadow: '0 4px 16px rgba(46,52,64,0.03)',
                  color: 'var(--accent-warm)',
                  fontFamily: 'DM Sans, sans-serif',
                  fontWeight: 300,
                  fontSize: '0.95rem',
                  lineHeight: 1.5,
                  wordBreak: 'break-word',
                }}
              >
                {msg.text}
              </div>
              {timeStr && <StaggerTimestamp time={timeStr} />}
            </div>
          );
        })}
      </div>

      {/* Input */}
      <div className="os-liquid-glass" style={{
        position: 'absolute', bottom: 0, left: 0, right: 0,
        padding: '16px 20px',
        borderTop: '1px solid rgba(255,255,255,0.3)',
        zIndex: 10,
        boxShadow: '0 -4px 12px rgba(46,52,64,0.04)',
      }}>
        <form onSubmit={handleSend} style={{ display: 'flex', gap: 10, alignItems: 'center' }}>
          <input
            type="text"
            className="glass-input"
            value={inputText}
            onChange={(e) => { setInputText(e.target.value); setInputTyping(e.target.value.length > 0); }}
            onFocus={() => setInputTyping(true)}
            onBlur={() => setInputTyping(inputText.length > 0)}
            placeholder="Type your signal..."
            style={{
              flex: 1,
              animation: inputTyping ? 'input-pulse 1.2s ease-in-out infinite' : 'none',
              willChange: 'transform',
            }}
          />
          <button
            type="submit"
            className="glass-button"
            disabled={!inputText.trim()}
          >
            Send
          </button>
        </form>
      </div>
    </div>
  );
}
