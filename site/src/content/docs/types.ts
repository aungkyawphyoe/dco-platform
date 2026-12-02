export type DocBlock =
  | { kind: "paragraph" | "note" | "warning"; text: string }
  | { kind: "steps"; heading?: string; items: string[] }
  | { kind: "table"; heading?: string; headers: string[]; rows: string[][] }
  | { kind: "screenshot"; src: string; alt: string; width: number; height: number };

export type DocArticle = {
  slug: string;
  title: string;
  updatedOn?: string;
  blocks: DocBlock[];
};
