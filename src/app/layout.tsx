import type { Metadata } from "next";
import "./globals.css";
import { AuthProvider } from "../context/AuthContext";
import ShaderBackground from "@/components/ShaderBackground";

export const metadata: Metadata = {
  title: "YoChat — Velvet Ember",
  description: "A real-time bioluminescent chat experience",
};

export const viewport: import("next").Viewport = {
  width: "device-width",
  initialScale: 1,
  viewportFit: "cover",
  themeColor: "#ECEFF4",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>
        <AuthProvider>
          {/* WebGL caustic shader canvas — sits at z-index -2 */}
          <ShaderBackground />
          {/* App content sits above canvas via position: absolute */}
          <div style={{ position: "relative", zIndex: 1, height: "100vh", width: "100vw" }}>
            {children}
          </div>
        </AuthProvider>
      </body>
    </html>
  );
}
