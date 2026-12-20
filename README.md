# Odoo Backup & Migration Skill for Claude

![Odoo Backup & Migration](assets/social-preview.png)

![License: MIT](https://img.shields.io/badge/license-MIT-green) ![Odoo 16–20](https://img.shields.io/badge/Odoo-16%E2%80%9320-714B67) ![Claude Skill](https://img.shields.io/badge/Claude-Skill-D97757) ![Works with Claude Code](https://img.shields.io/badge/Claude%20Code-ready-blue)

**Stop losing attachments, sending duplicate emails and breaking crons when you move Odoo.**

[⬇️ Download the skill (.zip)](https://github.com/faizanhnf196-cloud/odoo-backup-migration-skill/releases/latest) · [How to install](#install) · [Helper scripts](#helper-scripts)

## See it in action

A real chat in Claude: asking it to move a 9 GB Odoo 18 Enterprise database from Odoo.sh to an Ubuntu VPS. Claude loads the skill and returns a step-by-step plan with a rehearsal, a safe cutover and a final checklist.

![Demo: Claude using the odoo-backup-migration skill](assets/odoo-backup-migration-demo.gif)

A free Claude skill that guides you through **backing up, restoring and migrating Odoo** (database + filestore + addons), especially moving production from **Odoo.sh to an on-premise or self-hosted server**.

It acts like a senior Odoo DevOps engineer: it asks for the facts it needs, gives copy-ready commands with your real names and paths, warns before anything destructive, and finishes with a verification checklist.

## What it covers

- **Backups:** Odoo.sh (Backups tab or SSH to `backup.daily`) and on-premise (`pg_dump` + filestore)
- **Target server setup:** Odoo/Enterprise version match, PostgreSQL and extensions (e.g. pgvector on Odoo 18+), systemd, workers, Nginx + HTTPS, `proxy_mode`, `list_db = False`, firewall
- **Cutover runbook:** cut-off time, server-to-server `rsync` with checksums, background restore, filestore ownership, module update, `web.base.url`, Enterprise re-registration, DNS switch
- **Troubleshooting:** missing images/attachments, emails or crons not working, missing extensions, version mismatches, registration banners, websocket issues

## Safety rules built in

- Always moves **both** the database and the filestore
- Never restores a **neutralized** staging backup as production
- Neutralizes test copies and blocks outbound SMTP on the rehearsal server, so they never email real customers
- Never lets two servers run crons or send mail for the same database
- Never asks for or stores passwords, API keys or subscription codes
- Stops and asks before destructive commands (`dropdb`, `rm -rf`, DNS changes)

## Install

### Claude.ai / Claude Desktop
1. Download `odoo-backup-migration.zip` from the [Releases](../../releases) page.
2. In Claude, open **Settings → Capabilities → Skills**.
3. Click **Upload skill** and choose the zip.
4. Make sure the skill is switched on.

### Claude Code
```bash
git clone https://github.com/faizanhnf196-cloud/odoo-backup-migration-skill.git
cp -r odoo-backup-migration-skill/odoo-backup-migration ~/.claude/skills/
```

## Helper scripts

Ready-to-use scripts in [`scripts/`](scripts/), used by the skill and usable on their own:

| Script | What it does |
| --- | --- |
| [`odoo_backup.sh`](scripts/odoo_backup.sh) | Dumps the database **and** archives the filestore, then verifies both and writes checksums |
| [`odoo_restore.sh`](scripts/odoo_restore.sh) | Restores into a **new** database (refuses to overwrite), places the filestore and fixes ownership |
| [`neutralize.sql`](scripts/neutralize.sql) | Makes a **test copy** safe: disables mail servers and crons, resets base URL and database UUID |

```bash
./scripts/odoo_backup.sh mydb /var/lib/odoo /opt/odoo-backups
./scripts/odoo_restore.sh mydb_test /opt/odoo-backups/mydb_2026-12-20_0300.dump /opt/odoo-backups/mydb_2026-12-20_0300_filestore.tar.gz
psql -d mydb_test -f scripts/neutralize.sql   # test copies only, never production
```

## Example requests

- "Back up my Odoo 20 database `mydb` on my Ubuntu server."
- "Move a 9 GB Odoo.sh production database to my own VPS."
- "Images are missing after I restored my Odoo database. What went wrong?"
- "Set up nightly backups for my self-hosted Odoo."

## Important

Always rehearse on a test copy before touching production, and keep the original backup untouched as a rollback point. This skill gives guidance; you are responsible for running commands on your own systems.

## Author

**Muhammad Faizan** – Senior Odoo & Python Developer (Odoo 12–20), Dubai, UAE
[LinkedIn](https://www.linkedin.com/in/muhammad-faizan-a458b4a0/)

## Thanks

- [Krishnam Murarka](https://www.linkedin.com/in/krishnamm/) for the tip to block outbound SMTP on the rehearsal server.

## Contributing

Found a mistake or have a migration tip? Open an issue or a pull request. If this saved you time, please ⭐ the repo so other Odoo developers can find it.

## License

MIT – free to use, change and share.
