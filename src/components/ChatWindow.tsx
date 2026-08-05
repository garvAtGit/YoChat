"use client";

import React, { useState, useEffect, useRef } from 'react';
import { useAuth } from '@/context/AuthContext';
import { subscribeToMessages, sendMessage } from '@/services/dataService';
import AvatarCanvas from '@/components/AvatarCanvas';
import { ChatMessage } from '@/types/chat';

function StaggerTimestamp({ time }: { time: string }) {
  return (
    <span className="timestamp-text">
      {[...time].map((ch, i) => (
        <span key={i} style={{ animationDelay: `${i * 25}ms` }} className="timestamp-char">{ch}</span>
      ))}
    </span>
  );
}

interface ChatWindowProps {
  activeChat: { id: string; otherUser: { username?: string; email?: string } } | null;
  onBack?: () => void;
}

export default function ChatWindow({ activeChat, onBack }: ChatWindowProps) {
  const { user } = useAuth();
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [inputText, setInputText] = useState('');
  const [optimisticMessages, setOptimisticMessages] = useState<ChatMessage[]>([]);
  const [inputTyping, setInputTyping] = useState(false);
  const containerRef = useRef<HTMLDivElement>(null);

  const scrollToBottom = () => {
    if (containerRef.current) {
      containerRef.current.scrollTo({ top: containerRef.current.scrollHeight, behavior: 'smooth' });
    }
  };

  useEffect(() => {
    if (!activeChat) return;
    const unsub = subscribeToMessages(activeChat.id, (msgs) => {
      setMessages(msgs);
      setOptimisticMessages([]);
      requestAnimationFrame(() => requestAnimationFrame(scrollToBottom));
    });
    return () => unsub();
  }, [activeChat]);

  useEffect(() => { scrollToBottom(); }, [messages, optimisticMessages]);

  const handleSend = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!inputText.trim() || !activeChat || !user) return;
    const text = inputText.trim();
    setInputText('');
    const tempMsg: ChatMessage = {
      id: `temp_${Date.now()}`,
      chatId: activeChat.id,
      senderId: user.uid,
      text,
      createdAt: new Date(),
      isOptimistic: true,
      status: 'sent'
    };
    setOptimisticMessages((prev) => [...prev, tempMsg]);
    try {
      await sendMessage(activeChat.id, text, user.uid);
    } catch (error) {
      console.error(error);
    }
  };

  if (!activeChat) {
    return (
      <div className="glass-panel-elevated chat-empty">
        <div className="empty-icon">💬</div>
        <h2>Echoes in the void</h2>
        <p>Select a contact to begin your secure signal stream.</p>
      </div>
    );
  }

  const allMessages = [...messages, ...optimisticMessages];
  const otherName = activeChat.otherUser?.username || activeChat.otherUser?.email || 'Unknown';

  return (
    <div className="glass-panel-elevated chat-panel">
      <div className="chat-header os-liquid-glass">
        {onBack && <button onClick={onBack} className="mobile-back">←</button>}
        <AvatarCanvas username={otherName} size={40} />
        <div className="chat-header-meta">
          <div className="chat-title">{otherName}</div>
          <div className="chat-sub">Active now</div>
        </div>
      </div>

      <div className="messages-scroll" ref={containerRef}>
        {allMessages.map((msg) => {
          const isOwn = msg.senderId === user?.uid;
          const ts = msg.createdAt && 'toDate' in msg.createdAt ? msg.createdAt.toDate() : (msg.createdAt instanceof Date ? msg.createdAt : null);
          const timeStr = ts ? new Date(ts).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }) : '';
          return (
            <div key={msg.id} className={`message-row ${isOwn ? 'message-own' : 'message-other'}`}>
              {!isOwn && <AvatarCanvas username={otherName} size={24} />}
              <div>
                <div className={isOwn ? 'bubble-own' : 'bubble-other'}>{msg.text}</div>
                {timeStr && <StaggerTimestamp time={timeStr} />}
              </div>
            </div>
          );
        })}
      </div>

      <form onSubmit={handleSend} className="chat-input-row os-liquid-glass">
        <input
          aria-label="Type message"
          className="glass-input"
          value={inputText}
          onChange={(e) => { setInputText(e.target.value); setInputTyping(e.target.value.length > 0); }}
          onFocus={() => setInputTyping(true)}
          onBlur={() => setInputTyping(inputText.length > 0)}
          placeholder="Type your signal..."
          autoComplete="off"
        />
        <button type="submit" className="glass-button" disabled={!inputText.trim()}>Send</button>
      </form>
    </div>
  );
}
