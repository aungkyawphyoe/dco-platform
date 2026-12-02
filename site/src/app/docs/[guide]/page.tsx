import { notFound, redirect } from "next/navigation";
import { articleHref, guides } from "@/content/docs/catalog";

export default async function GuidePage({ params }: { params: Promise<{ guide: string }> }) {
  const { guide: slug } = await params;
  const guide = guides.find(item => item.slug === slug);
  if (!guide) notFound();
  redirect(articleHref(slug, guide.articles.en[0].slug));
}
