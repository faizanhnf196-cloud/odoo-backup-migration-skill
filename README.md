# Odoo Backup & Migration Skill for Claude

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
- Neutralizes test copies so they never email real customers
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

## License

MIT – free to use, change and share.
