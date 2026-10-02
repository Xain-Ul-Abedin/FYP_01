import './globals.css';
import type { Metadata } from 'next';

export const metadata: Metadata = {
  title: 'Syncra Admin CRM & Central API Gateway',
  description: 'SuperAdmin Operational Control Center & Live Telemetry for Syncra Ecosystem',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className="bg-[#121415] text-[#f5f5f5] antialiased">
        {children}
      </body>
    </html>
  );
}
