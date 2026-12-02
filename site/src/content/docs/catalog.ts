import type { Locale } from "@/i18n/locales";
import fleetPortalEn from "./fleet-portal.en";
import fleetPortalMy from "./fleet-portal.my";
import fleetDriverEn from "./fleet-driver.en";
import fleetDriverMy from "./fleet-driver.my";
import personalMobileEn from "./personal-mobile.en";
import personalMobileMy from "./personal-mobile.my";
import type { DocArticle } from "./types";

export const DOCS_IMPORTED_ON = "2026-12-02";

type DocGuide = {
  slug: string;
  labels: Record<Locale, { title: string; summary: string }>;
  articles: Record<Locale, DocArticle[]>;
};

export const guides: DocGuide[] = [
  {
    slug: "fleet-portal",
    labels: {
      en: { title: "Fleet Portal", summary: "Set up your fleet, assign drivers, and manage inspections, repairs, and operating costs." },
      my: { title: "Fleet Portal", summary: "ယာဉ်အုပ်စုကို စတင်သတ်မှတ်ပါ။ ယာဉ်မောင်းများကို တာဝန်ပေးပြီး စစ်ဆေးမှု၊ ပြုပြင်မှုနှင့် လုပ်ငန်းကုန်ကျစရိတ်များကို စီမံပါ။" },
    },
    articles: { en: fleetPortalEn, my: fleetPortalMy },
  },
  {
    slug: "fleet-driver",
    labels: {
      en: { title: "Fleet Driver app", summary: "Find your assigned vehicle, inspect it before a trip, and record fuel or report an issue." },
      my: { title: "ယာဉ်မောင်းအက်ပ်", summary: "တာဝန်ပေးထားသောယာဉ်ကို ရှာဖွေပါ။ ခရီးမစမီ စစ်ဆေးပြီး ဆီဖြည့်မှုကို မှတ်တမ်းတင်ပါ သို့မဟုတ် ပြဿနာတင်ပြပါ။" },
    },
    articles: { en: fleetDriverEn, my: fleetDriverMy },
  },
  {
    slug: "personal-mobile",
    labels: {
      en: { title: "Personal Mobile app", summary: "Set up your garage and keep track of your own vehicle’s fuel, expenses, and service history." },
      my: { title: "ကိုယ်ပိုင်ယာဉ်အက်ပ်", summary: "သင့် Garage ကို စတင်သတ်မှတ်ပြီး ကိုယ်ပိုင်ယာဉ်၏ ဆီဖြည့်မှု၊ ကုန်ကျစရိတ်နှင့် ပြုပြင်ထိန်းသိမ်းမှုမှတ်တမ်းများကို သိမ်းဆည်းပါ။" },
    },
    articles: { en: personalMobileEn, my: personalMobileMy },
  },
];

export function articleHref(guide: string, article: string) {
  return `/docs/${guide}/${article}`;
}

export function getGuideNavigation(locale: Locale) {
  return guides.map(guide => ({
    slug: guide.slug,
    ...guide.labels[locale],
    articles: guide.articles[locale].map(article => ({
      slug: article.slug,
      title: article.title,
      href: articleHref(guide.slug, article.slug),
    })),
  }));
}
