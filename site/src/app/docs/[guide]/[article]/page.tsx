import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";
import { notFound } from "next/navigation";
import { articleHref, DOCS_IMPORTED_ON, getGuideNavigation, guides } from "@/content/docs/catalog";
import { docsLabels } from "@/content/docs/labels";
import type { DocBlock } from "@/content/docs/types";
import { getLocale } from "@/i18n/dictionary";
import type { Locale } from "@/i18n/locales";

type ArticlePageProps = {
  params: Promise<{ guide: string; article: string }>;
};

function getArticle(route: Awaited<ArticlePageProps["params"]>, locale: Locale) {
  const guide = guides.find(item => item.slug === route.guide);
  if (!guide) notFound();
  const articles = guide.articles[locale];
  const index = articles.findIndex(item => item.slug === route.article);
  if (index === -1) notFound();
  return { guide, article: articles[index], previous: articles[index - 1], next: articles[index + 1] };
}

export async function generateMetadata({ params }: ArticlePageProps): Promise<Metadata> {
  const [route, locale] = await Promise.all([params, getLocale()]);
  const { article, guide } = getArticle(route, locale);
  const introduction = article.blocks.find(block => block.kind === "paragraph");
  return {
    title: article.title,
    description: introduction && "text" in introduction ? introduction.text : guide.labels[locale].summary,
  };
}

type Labels = (typeof docsLabels)[Locale];

function Outline({ links, label }: { links: { id: string; title: string }[]; label: string }) {
  return <nav aria-label={label}>
    <ul>{links.map(link => <li key={link.id}><a href={`#${link.id}`}>{link.title}</a></li>)}</ul>
  </nav>;
}

function GuideList({ groups, route, label }: {
  groups: ReturnType<typeof getGuideNavigation>;
  route: Awaited<ArticlePageProps["params"]>;
  label: string;
}) {
  return <nav aria-label={label} className="docs-guide-list">
    {groups.map(group => (
      <details key={group.slug} open={group.slug === route.guide}>
        <summary>{group.title}</summary>
        <ul>{group.articles.map(article => (
          <li key={article.slug}>
            <Link href={article.href}
              aria-current={group.slug === route.guide && article.slug === route.article ? "page" : undefined}>
              {article.title}
            </Link>
          </li>
        ))}</ul>
      </details>
    ))}
  </nav>;
}

function ArticleBody({ blocks, labels }: { blocks: DocBlock[]; labels: Labels }) {
  let step = 1;
  let foundReference = false;
  let foundScreenshot = false;

  return <div className="docs-prose">
    {blocks.map((block, index) => {
      switch (block.kind) {
        case "paragraph":
          return <p key={index}>{block.text}</p>;
        case "steps": {
          const start = step;
          step += block.items.length;
          return <div key={index}>
            {start === 1 && <h2 id="steps">{block.heading ?? labels.steps}</h2>}
            <ol start={start}>{block.items.map((item, itemIndex) => <li key={itemIndex}>{item}</li>)}</ol>
          </div>;
        }
        case "table": {
          const first = !foundReference;
          foundReference = true;
          return <div key={index}>
            {first && <h2 id="reference">{block.heading ?? labels.reference}</h2>}
            <div className="docs-table">
              <table>
                <thead><tr>{block.headers.map((cell, column) => <th key={column} scope="col">{cell}</th>)}</tr></thead>
                <tbody>{block.rows.map((row, rowIndex) => <tr key={rowIndex}>
                  {row.map((cell, column) => <td key={column}>{cell}</td>)}
                </tr>)}</tbody>
              </table>
            </div>
          </div>;
        }
        case "screenshot": {
          const first = !foundScreenshot;
          foundScreenshot = true;
          return <figure key={index} id={first ? "screenshot" : undefined} className="docs-screenshot">
            <a href={block.src} target="_blank" rel="noreferrer"
              aria-label={`${labels.viewScreenshot} — ${block.alt}`}>
              <Image src={block.src} alt={block.alt} width={block.width} height={block.height}
                sizes="(min-width: 1100px) 700px, 90vw" />
            </a>
            <figcaption>{block.alt}</figcaption>
          </figure>;
        }
        case "note":
        case "warning":
          return <aside key={index} className={`docs-callout docs-callout-${block.kind}`}>
            <strong>{labels[block.kind]}</strong>
            <p>{block.text}</p>
          </aside>;
      }
    })}
  </div>;
}

export default async function ArticlePage({ params }: ArticlePageProps) {
  const [route, locale] = await Promise.all([params, getLocale()]);
  const { article, guide, previous, next } = getArticle(route, locale);
  const groups = getGuideNavigation(locale);
  const labels = docsLabels[locale];
  const updatedOn = article.updatedOn ?? DOCS_IMPORTED_ON;
  const updatedDate = new Intl.DateTimeFormat(locale, { dateStyle: "long", timeZone: "UTC" }).format(new Date(updatedOn));
  const outline = [{ id: "overview", title: labels.overview }];
  for (const block of article.blocks) {
    const entry = block.kind === "steps" ? { id: "steps", title: block.heading ?? labels.steps }
      : block.kind === "table" ? { id: "reference", title: block.heading ?? labels.reference }
      : block.kind === "screenshot" ? { id: "screenshot", title: labels.screenshot }
      : null;
    if (entry && !outline.some(link => link.id === entry.id)) outline.push(entry);
  }

  return <div className="docs-article-layout">
    <aside className="docs-desktop-guides">
      <GuideList groups={groups} route={route} label={labels.guideMenu} />
    </aside>
    <details className="docs-mobile-guides-menu">
      <summary>{labels.guideMenu}</summary>
      <GuideList groups={groups} route={route} label={labels.guideMenu} />
    </details>
    <article className="docs-article">
      <p className="docs-article-guide">{guide.labels[locale].title}</p>
      <h1 id="overview">{article.title}</h1>
      <details className="docs-mobile-outline">
        <summary>{labels.onThisPage}</summary>
        <Outline links={outline} label={labels.onThisPage} />
      </details>
      <ArticleBody blocks={article.blocks} labels={labels} />
      <p className="docs-last-updated">
        {labels.lastUpdated}{" "}<time dateTime={updatedOn}>{updatedDate}</time>
      </p>
      {(previous || next) && <nav className="docs-pagination" aria-label={labels.previousNext}>
        {previous && <Link href={articleHref(guide.slug, previous.slug)}>
          <small>{labels.previous}</small>{previous.title}
        </Link>}
        {next && <Link className="docs-next" href={articleHref(guide.slug, next.slug)}>
          <small>{labels.next}</small>{next.title}
        </Link>}
      </nav>}
    </article>
    <aside className="docs-desktop-outline">
      <h2>{labels.onThisPage}</h2>
      <Outline links={outline} label={labels.onThisPage} />
    </aside>
  </div>;
}
