"use client";

import { useAuth } from "@/context/AuthContext";
import Auth from "@/components/Auth";
import ChatApp from "@/components/ChatApp";

export default function Home() {
  const { user, loading } = useAuth();

  if (loading) {
    return (
      <div className="page-shell">
        <div className="glass-panel panel-loading">
          <h2>Loading YoChat…</h2>
          <p>Preparing your liquid chat experience.</p>
        </div>
      </div>
    );
  }

  return (
    <main className="page-shell">
      {user ? <ChatApp /> : <Auth />}
    </main>
  );
}
