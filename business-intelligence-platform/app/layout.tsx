import type { Metadata } from "next";
import "./globals.css";
export const metadata: Metadata = {
  title: "Business Intelligence | Command Centre",
  description: "A modular business intelligence and management platform."
};
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="en"><body>{children}</body></html>;
}