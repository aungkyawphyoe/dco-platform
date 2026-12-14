import type { Metadata } from "next";
import { Barlow, IBM_Plex_Mono, IBM_Plex_Sans } from "next/font/google";
import localFont from "next/font/local";
import { cookies, headers } from "next/headers";
import { THEME_COOKIE, THEME_INIT_SCRIPT, themeClassFromCookie } from "@dco/ui/lib/theme";
import { Providers } from "./providers";
import { getFleetCopy } from "@/i18n/dictionary";
import "./globals.css";

const barlow = Barlow({
  variable: "--font-barlow",
  subsets: ["latin"],
  weight: ["500", "600", "700"],
});

const plexSans = IBM_Plex_Sans({
  variable: "--font-plex-sans",
  subsets: ["latin"],
  weight: ["400", "500", "600"],
});

const plexMono = IBM_Plex_Mono({
  variable: "--font-plex-mono",
  subsets: ["latin"],
  weight: ["400", "500"],
});

const myanmar = localFont({
  src: "./fonts/NotoSansMyanmar.woff2",
  variable: "--font-myanmar",
  weight: "400 700",
  preload: false,
  adjustFontFallback: false,
  declarations: [{ prop: "unicode-range", value: "U+1000-109F,U+200C-200D,U+25CC,U+A9E0-A9FF,U+AA60-AA7F,U+116D0-116FF" }],
});

export async function generateMetadata(): Promise<Metadata> {
  const { dictionary } = await getFleetCopy();
  return dictionary.meta;
}

export default async function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  const [cookieStore, requestHeaders, copy] = await Promise.all([cookies(), headers(), getFleetCopy()]);
  const nonce = requestHeaders.get("x-nonce") ?? undefined;
  const theme = themeClassFromCookie(cookieStore.get(THEME_COOKIE)?.value);

  return (
    <html lang={copy.locale} className={theme} suppressHydrationWarning>
      <body
        suppressHydrationWarning
        className={`${barlow.variable} ${plexSans.variable} ${plexMono.variable} ${myanmar.variable} bg-bg font-sans text-ink antialiased`}
      >
        <script nonce={nonce} dangerouslySetInnerHTML={{ __html: THEME_INIT_SCRIPT }} />
        <Providers copy={copy} unifiedInbox={process.env.FLEET_UNIFIED_INBOX !== "off"}>{children}</Providers>
      </body>
    </html>
  );
}
