import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "CODE CLASH // Admin Control",
  description: "Self-hosted community analytics, announcements, notifications & APK update management.",
};

export default function RootLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body className="bg-obsidian text-offwhite min-h-screen antialiased">
        {children}
      </body>
    </html>
  );
}
