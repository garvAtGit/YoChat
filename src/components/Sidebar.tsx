"use client";

import React, { useState, useEffect } from 'react';
import { useAuth } from '@/context/AuthContext';
import { subscribeToActiveChats } from '@/services/dataService';
import AvatarCanvas from '@/components/AvatarCanvas';
import { UserData, ChatMeta } from '@/types/chat';

export default function Sidebar({ onSelectUserAction, activeChatId }: { onSelectUserAction: (user: UserData) => void; activeChatId?: string }) {
  const { user, allUsers } = useAuth();
  const [searchQuery, setSearchQuery] = useState('');
  const [activeChats, setActiveChats] = useState<ChatMeta[]>([]);
  const [inputTyping, setInputTyping] = useState(false);

  const filteredUsers = allUsers.filter((u) => u.uid !== user?.uid && u.searchName?.includes(searchQuery.toLowerCase()));

  useEffect(() => {
    if (!user) return;
    const unsubscribe = subscribeToActiveChats(user.uid, (chats) => setActiveChats(chats));
    return () => unsubscribe();
  }, [user]);

  const myUsername = user?.displayName || user?.email || 'You';

  return (
    <section className="sidebar-glass">
      <header className="sidebar-head os-liquid-glass">
        <div className="logo-row">
          <div className="brand-pill">
            <span className="brand-dot" />
            <span className="brand-text">YoChat</span>
          </div>
          <span className="brand-sub">Velvet Ember</span>
        </div>
        <input
          aria-label="Search contacts"
          className="glass-input"
          placeholder="Search the abyss..."
          value={searchQuery}
          onChange={(e) => setSearchQuery(e.target.value)}
          onFocus={() => setInputTyping(true)}
          onBlur={() => setInputTyping(false)}
          autoComplete="off"
          style={{ animation: inputTyping ? 'input-pulse 1.2s ease-in-out infinite' : 'none' }}
        />
      </header>

      <div className="sidebar-list" role="list">
        {searchQuery.length > 0 ? (
          <>
            <div className="list-label">Search Results</div>
            {filteredUsers.length === 0 ? (
              <div className="list-empty">No signals detected…</div>
            ) : (
              filteredUsers.map((u) => (
                <button key={u.uid} onClick={() => onSelectUserAction(u)} className="user-row" type="button">
                  <AvatarCanvas username={u.username || u.uid} size={36} />
                  <div className="user-meta">
                    <div className="user-name">{u.username || u.email || 'Unknown'}</div>
                    <div className="user-sub">Transmit signal</div>
                  </div>
                  <span className="online-dot" />
                </button>
              ))
            )}
          </>
        ) : (
          <>
            <div className="list-label">Active Connections</div>
            {activeChats.length === 0 ? (
              <div className="list-empty">Search for another entity to connect.</div>
            ) : (
              activeChats.map((chat) => {
                const otherUid = chat.participants.find((p) => p !== user?.uid) ?? '';
                const otherDetails = chat.participantDetails?.[otherUid];
                const name = otherDetails?.username || 'Unknown Entity';
                const isActive = activeChatId === chat.id;

                return (
                  <button
                    key={chat.id}
                    onClick={() => onSelectUserAction({ uid: otherUid, username: name, searchName: name.toLowerCase() })}
                    className={`user-row ${isActive ? 'user-row-active' : ''}`}
                    type="button"
                  >
                    <AvatarCanvas username={name} size={40} />
                    <div className="user-meta">
                      <div className="user-name">{name}</div>
                    </div>
                    <span className="online-dot" />
                  </button>
                );
              })
            )}
          </>
        )}
      </div>

      <footer className="sidebar-footer os-liquid-glass">
        <div className="footer-info">
          <AvatarCanvas username={myUsername} size={34} />
          <div>
            <div className="footer-name">{myUsername}</div>
            <div className="footer-state">Connected</div>
          </div>
        </div>
        <span className="online-dot" />
      </footer>
    </section>
  );
}
