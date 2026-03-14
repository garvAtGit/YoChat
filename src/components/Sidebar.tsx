"use client";

import React, { useState, useEffect } from 'react';
import { useAuth, UserData } from '@/context/AuthContext';
import { subscribeToActiveChats } from '@/services/dataService';
import AvatarCanvas from '@/components/AvatarCanvas';

export default function Sidebar({ onSelectUserAction, activeChatId }: { onSelectUserAction: (user: any) => void; activeChatId?: string }) {
  const { user, allUsers } = useAuth();
  const [searchQuery, setSearchQuery] = useState('');
  const [activeChats, setActiveChats] = useState<any[]>([]);
  const [inputTyping, setInputTyping] = useState(false);

  const filteredUsers = allUsers.filter(u =>
    u.uid !== user?.uid &&
    u.searchName?.includes(searchQuery.toLowerCase())
  );

  useEffect(() => {
    if (!user) return;
    const unsubscribe = subscribeToActiveChats(user.uid, (chats: any) => setActiveChats(chats));
    return () => unsubscribe();
  }, [user]);

  const myUsername = (user as any)?.username || user?.email || 'You';

  return (
    <div
      className="glass-panel"
      style={{
        width: '100%',
        position: 'relative',
        height: '100%',
        overflow: 'hidden',
      }}
    >
      {/* Header / Logo */}
      <div className="os-liquid-glass" style={{ position: 'absolute', top: 0, left: 0, right: 0, padding: '22px 20px 16px', borderBottom: '1px solid rgba(255,255,255,0.3)', zIndex: 10 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '16px' }}>
          <h2 style={{ fontFamily: 'Syne, sans-serif', fontWeight: 800, fontSize: '1.4rem', color: 'var(--accent-warm)' }}>
            YoChat
          </h2>
          {/* Animated logo dot */}
          <div style={{
            width: 8, height: 8, borderRadius: '50%',
            background: 'var(--accent-primary)',
            boxShadow: '0 0 10px rgba(255,209,220,0.8)',
            animation: 'logo-dot-pulse 2s ease-in-out infinite',
            willChange: 'transform',
          }} />
        </div>
        <input
          className="glass-input"
          placeholder="Search the abyss..."
          value={searchQuery}
          onChange={(e) => setSearchQuery(e.target.value)}
          onFocus={() => setInputTyping(true)}
          onBlur={() => setInputTyping(false)}
          style={{
            animation: inputTyping ? 'input-pulse 1.2s ease-in-out infinite' : 'none',
          }}
        />
      </div>

      {/* List */}
      <div style={{ position: 'absolute', inset: 0, overflowY: 'auto', paddingTop: '130px', paddingBottom: '90px', paddingLeft: '10px', paddingRight: '10px' }}>
        {searchQuery.length > 0 ? (
          <>
            <div className="label" style={{ padding: '8px 12px', fontSize: '0.72rem', color: 'var(--text-muted)', textTransform: 'uppercase', letterSpacing: '0.08em' }}>
              Search Results
            </div>
            {filteredUsers.length === 0 && (
              <div style={{ padding: '10px 12px', color: 'var(--text-muted)', fontSize: '0.9rem' }}>No signals detected…</div>
            )}
            {filteredUsers.map((u: UserData) => (
              <div
                key={u.uid}
                onClick={() => onSelectUserAction(u)}
                style={{
                  padding: '10px 14px',
                  borderRadius: '16px',
                  marginBottom: '6px',
                  display: 'flex',
                  alignItems: 'center',
                  gap: '12px',
                  background: 'rgba(255,255,255,0.15)',
                  border: '1px solid rgba(255,255,255,0.2)',
                  transition: 'background 0.3s, box-shadow 0.3s',
                }}
              >
                <AvatarCanvas username={u.username || u.uid} size={36} />
                <div>
                  <div
                    className="username-shimmer"
                    style={{ fontFamily: 'Syne, sans-serif', fontWeight: 700, fontSize: '0.9rem' }}
                  >
                    {u.username}
                  </div>
                  <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Transmit signal</div>
                </div>
                <div className="online-dot" style={{ marginLeft: 'auto' }} />
              </div>
            ))}
          </>
        ) : (
          <>
            <div className="label" style={{ padding: '8px 12px', fontSize: '0.72rem', color: 'var(--text-muted)', textTransform: 'uppercase', letterSpacing: '0.08em' }}>
              Active Connections
            </div>
            {activeChats.length === 0 ? (
              <div style={{ padding: '10px 12px', color: 'var(--text-muted)', fontSize: '0.9rem' }}>Search for another entity to connect.</div>
            ) : (
              activeChats.map((chat: any) => {
                const otherUid = chat.participants.find((p: string) => p !== user?.uid);
                const otherDetails = chat.participantDetails[otherUid];
                const isActive = activeChatId === chat.id;
                const name = otherDetails?.username || 'Unknown Entity';

                return (
                  <div
                    key={chat.id}
                    onClick={() => onSelectUserAction({ uid: otherUid, username: name })}
                    style={{
                      padding: '10px 14px 10px 10px',
                      borderRadius: '16px',
                      marginBottom: '6px',
                      display: 'flex',
                      alignItems: 'center',
                      gap: '12px',
                      background: isActive ? 'linear-gradient(90deg, rgba(255,255,255,0.4) 0%, rgba(255,255,255,0.1) 100%)' : 'transparent',
                      border: '1px solid transparent',
                      borderLeft: isActive ? '3px solid var(--accent-primary)' : '1px solid transparent',
                      position: 'relative',
                      transition: 'all 0.3s ease',
                    }}
                  >
                    {/* Subtle active glow */}
                    {isActive && (
                      <div style={{
                        position: 'absolute', left: 0, top: 0, bottom: 0, width: '40px',
                        background: 'linear-gradient(90deg, rgba(255,209,220,0.3) 0%, transparent 100%)',
                        pointerEvents: 'none',
                        borderRadius: '16px 0 0 16px',
                      }} />
                    )}
                    <AvatarCanvas username={name} size={40} />
                    <div style={{ flex: 1, minWidth: 0 }}>
                      <div style={{ fontFamily: 'Syne, sans-serif', fontWeight: 700, fontSize: '0.9rem', color: isActive ? 'var(--accent-warm)' : 'var(--text-muted)' }}>
                        {name}
                      </div>
                    </div>
                    <div className="online-dot" />
                  </div>
                );
              })
            )}
          </>
        )}
      </div>

      {/* Footer */}
      <div className="os-liquid-glass" style={{ position: 'absolute', bottom: 0, left: 0, right: 0, padding: '14px 18px', borderTop: '1px solid rgba(255,255,255,0.3)', display: 'flex', alignItems: 'center', gap: '10px', zIndex: 10 }}>
        <AvatarCanvas username={myUsername} size={34} />
        <div style={{ minWidth: 0 }}>
          <div style={{ fontSize: '0.8rem', fontFamily: 'Syne, sans-serif', fontWeight: 700, color: 'var(--accent-warm)', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
            {myUsername}
          </div>
          <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Connected</div>
        </div>
        <div className="online-dot" style={{ marginLeft: 'auto' }} />
      </div>
    </div>
  );
}
