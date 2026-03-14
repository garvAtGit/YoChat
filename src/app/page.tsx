"use client";

import { useAuth } from "@/context/AuthContext";
import Auth from "@/components/Auth";
import ChatApp from "@/components/ChatApp";

export default function Home() {
  const { user, loading } = useAuth();

  if (loading) {
    return (
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', minHeight: '100vh', width: '100%' }}>
        <div className="glass-panel" style={{ padding: '2rem', textAlign: 'center' }}>
          <h2 style={{ animation: 'pulse 1.5s infinite' }}>Loading YoChat...</h2>
        </div>
      </div>
    );
  }

  return (
    <main style={{ height: '100vh', width: '100vw', overflow: 'hidden' }}>
      {user ? <ChatApp /> : <Auth />}
    </main>
  );
}
