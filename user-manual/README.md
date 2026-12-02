# AutoX user manuals

Edit the English and Burmese tutorials in [the site docs catalog](../site/src/content/docs/). The marketing site and client Word manuals use this content and the same screenshots. The Word originals in `incoming/` are for reference. Keep screenshots with personal or vehicle identifiers out of the published assets.

## Generate the client manuals

Install the site dependencies and the Python export dependencies from the repository root.

```sh
npm ci --prefix site
python3 -m venv .venv
. .venv/bin/activate
python -m pip install -r site/scripts/manuals-requirements.txt
npm run docs:export --prefix site
```

The export writes six Word files and a checksum manifest into `user-manual/exports/`. Review the Word files before publishing. The site build and exporter both check that English and Burmese articles match by slug and order, dates are valid, and referenced screenshots are available. For the site, use the usual marketing deployment process from the same revision.

The Burmese Word manuals use Noto Sans Myanmar. Use a computer with that font installed for export review.

Set `DOCS_PYTHON` to a Python executable with the export dependencies if you use a different environment. Pass a directory after `--` to export to a different location.

## Update the existing client links

Configure this once with the Google account that can edit the client manuals. Each manual needs an existing Word file in Drive. Put the six filenames shown below and their Drive file IDs in `user-manual/drive-map.local.json`. Git ignores this file. The ID is the value between `/d/` and `/view` in a Drive file link.

```json
{
  "fleet-portal-admin-en.docx": "DRIVE_FILE_ID",
  "fleet-portal-admin-my.docx": "DRIVE_FILE_ID",
  "mobile-driver-en.docx": "DRIVE_FILE_ID",
  "mobile-driver-my.docx": "DRIVE_FILE_ID",
  "mobile-personal-en.docx": "DRIVE_FILE_ID",
  "mobile-personal-my.docx": "DRIVE_FILE_ID"
}
```

Set `DOCS_DRIVE_ACCESS_TOKEN` through your local OAuth tooling with a short-lived token authorized to edit those six files. Keep the token in your local environment. Use an OAuth flow with [per-file access](https://developers.google.com/workspace/drive/api/guides/api-specific-auth) when available. To use a different map file, set `DOCS_DRIVE_MAP` to its path.

After you review the export, run:

```sh
npm run docs:publish --prefix site
```

The command verifies all six targets in Drive before uploading. It updates changes in place, keeping each file ID and its sharing settings. If an upload stops partway, rerun the command with the same approved exports. Files already up to date are skipped.
