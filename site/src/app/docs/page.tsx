import type { Metadata } from "next";
import Link from "next/link";
import { getGuideNavigation } from "@/content/docs/catalog";
import { docsLabels } from "@/content/docs/labels";
import { SUPPORT_EMAIL } from "@/content/site";
import { getLocale } from "@/i18n/dictionary";

const popularGuides = [
  {
    guide: "fleet-portal",
    article: "users-and-roles",
    summary: {
      en: "Choose a role for each team member and give them the access they need.",
      my: "အဖွဲ့ဝင်တစ်ဦးချင်းစီအတွက် သင့်တော်တဲ့ အခန်းကဏ္ဍကို ရွေးပြီး လိုအပ်တဲ့ အသုံးပြုခွင့်ကို ပေးပါ။",
    },
  },
  {
    guide: "fleet-portal",
    article: "add-a-vehicle",
    summary: {
      en: "Create the vehicle record that connects drivers, inspections, service history, and costs.",
      my: "ယာဉ်မောင်း၊ စစ်ဆေးမှု၊ ပြုပြင်ထိန်းသိမ်းမှုနဲ့ ကုန်ကျစရိတ်တွေကို ချိတ်ဆက်ပေးမယ့် ယာဉ်မှတ်တမ်းတစ်ခု ဖန်တီးပါ။",
    },
  },
  {
    guide: "fleet-portal",
    article: "assign-the-vehicle",
    summary: {
      en: "Give a driver access to the right vehicle and check that their assignment is active.",
      my: "ယာဉ်မောင်းကို သက်ဆိုင်ရာယာဉ်အတွက် တာဝန်ပေးပြီး တာဝန်ပေးထားဆဲဖြစ်ကြောင်း စစ်ဆေးပါ။",
    },
  },
  {
    guide: "fleet-portal",
    article: "prepare-an-inspection-checklist",
    summary: {
      en: "Build a reusable checklist and review the inspections your drivers submit.",
      my: "ပြန်သုံးနိုင်တဲ့ စစ်ဆေးစာရင်းတစ်ခု ပြုလုပ်ပြီး ယာဉ်မောင်းတွေ ပေးပို့တဲ့ စစ်ဆေးမှုရလဒ်တွေကို ကြည့်ပါ။",
    },
  },
  {
    guide: "fleet-driver",
    article: "record-a-fuel-stop",
    summary: {
      en: "Record how much fuel you bought, what you paid, and the odometer reading.",
      my: "ဖြည့်ခဲ့တဲ့ ဆီပမာဏ၊ ပေးချေခဲ့တဲ့ငွေနဲ့ မိုင်တိုင်အမှတ်ကို မှတ်တမ်းတင်ပါ။",
    },
  },
];

export async function generateMetadata(): Promise<Metadata> {
  const labels = docsLabels[await getLocale()];
  return { title: labels.title, description: labels.description };
}

export default async function DocsPage() {
  const locale = await getLocale();
  const labels = docsLabels[locale];
  const guides = getGuideNavigation(locale);
  const [fleet] = guides;

  return <div className="docs-landing">
    <section className="docs-landing-hero">
      <h1>{labels.title}</h1>
      <p>{labels.landingIntro}</p>
      <Link className="action docs-start" href={fleet.articles[0].href}>{labels.firstSignIn}</Link>
    </section>
    <section className="docs-landing-section" aria-labelledby="choose-start">
      <h2 id="choose-start">{labels.chooseStart}</h2>
      <div className="docs-starting-points">
        {guides.map(guide => (
          <section className="docs-starting-point" key={guide.slug}>
            <h3>{guide.title}</h3>
            <p>{guide.summary}</p>
            <Link href={guide.articles[0].href}>{guide.articles[0].title}</Link>
          </section>
        ))}
      </div>
    </section>
    <section className="docs-landing-section" aria-labelledby="popular-guides">
      <h2 id="popular-guides">{labels.popular}</h2>
      <ul className="docs-popular">
        {popularGuides.map(item => {
          const article = guides.find(guide => guide.slug === item.guide)?.articles.find(article => article.slug === item.article);
          if (!article) return null;
          return <li key={article.href}>
            <Link href={article.href}>{article.title}</Link>
            <p>{item.summary[locale]}</p>
          </li>;
        })}
      </ul>
    </section>
    <section className="docs-landing-section docs-help" aria-labelledby="need-a-hand">
      <div>
        <h2 id="need-a-hand">{labels.help}</h2>
        <p>{labels.helpText}</p>
      </div>
      <a href={`mailto:${SUPPORT_EMAIL}`}>{SUPPORT_EMAIL}</a>
    </section>
  </div>;
}
