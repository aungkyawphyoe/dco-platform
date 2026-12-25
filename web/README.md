# AutoX Admin

The staff routes in [the admin route group](<src/app/(admin)>) follow the [Fleet Portal layout rules](../fleet-portal/AGENTS.md). The owner vehicle routes have their own layout.

## Fleet design references

| Fleet change | Admin implementation |
| --- | --- |
| `c9c7e52` ASCII Garage | Use the [generated theme](../docs/theme/README.md) and shared [UI components](../packages/ui/components). Barlow sets headings, IBM Plex Sans sets body text and IBM Plex Mono sets figures and IDs. |
| `a34f0f2` Navigation | [AdminShell](src/components/layout/admin-shell.tsx) follows [FleetShell](../fleet-portal/src/components/layout/fleet-shell.tsx). Give each destination a link and icon. Keep appearance and account controls in the top bar. |
| `3249666` Tabs and dialogs | Put records before history. Open create and edit forms in the shared Modal. The [user directory](<src/app/(admin)/users/directory.tsx>) also handles direct links to the create form. |
| `9f99d1a` Empty lists | Follow [Workshops](<../fleet-portal/src/app/(fleet)/workshops/page.tsx>). Keep the list heading visible and use EmptyState to explain the next action. |
| `0255fad` User guides | Keep [AdminGuideHeader](src/components/layout/admin-guide-header.tsx) instructions in sync with each destination’s controls. |

## Getting Started

First, run the development server:

```bash
npm run dev
# or
yarn dev
# or
pnpm dev
# or
bun dev
```

Open [http://localhost:3000](http://localhost:3000) with your browser to see the result.

Edit [the dashboard](<src/app/(admin)/page.tsx>) to change the admin landing page.

The [root layout](src/app/layout.tsx) loads the portal fonts through `next/font`.

## Learn More

To learn more about Next.js, take a look at the following resources:

- [Next.js Documentation](https://nextjs.org/docs) - learn about Next.js features and API.
- [Learn Next.js](https://nextjs.org/learn) - an interactive Next.js tutorial.

You can check out [the Next.js GitHub repository](https://github.com/vercel/next.js) - your feedback and contributions are welcome!

## Deploy on Vercel

The easiest way to deploy your Next.js app is to use the [Vercel Platform](https://vercel.com/new?utm_medium=default-template&filter=next.js&utm_source=create-next-app&utm_campaign=create-next-app-readme) from the creators of Next.js.

Check out our [Next.js deployment documentation](https://nextjs.org/docs/app/building-your-application/deploying) for more details.
