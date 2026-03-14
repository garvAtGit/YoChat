"use client";

import React, { useState } from 'react';
import { useAuth } from '@/context/AuthContext';
import { getChatId, initializeChat, logout } from '@/services/dataService';
import Sidebar from '@/components/Sidebar';
import ChatWindow from '@/components/ChatWindow';

export default function ChatApp() {
  const { user, allUsers } = useAuth();
  const [activeChat, setActiveChat] = useState<any>(null);

  const handleSelectUserAction = async (otherUser: any) => {
    if (!user || !otherUser?.uid) return;
    const myProfile = allUsers.find(u => u.uid === user.uid) || { uid: user.uid, username: user.email };
    const chatId = getChatId(user.uid, otherUser.uid);
    await initializeChat(chatId, myProfile, otherUser);
    setActiveChat({ id: chatId, otherUser });
  };

  return (
    <div className={`app-container ${activeChat ? 'chat-active' : ''}`}>
      <div className="sidebar-wrapper">
        <Sidebar onSelectUserAction={handleSelectUserAction} activeChatId={activeChat?.id} />
      </div>

      <div className="chat-wrapper">
        <ChatWindow activeChat={activeChat} onBack={() => setActiveChat(null)} />
      </div>

      {/* Floating Logout */}
      <button
        onClick={() => logout()}
        className="os-liquid-glass floating-logout"
      >
        Logout
      </button>
    </div>
  );
}
