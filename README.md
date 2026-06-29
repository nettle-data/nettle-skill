# Nettle Gateway Skill

A one-command [Agent Skill](https://agentskills.io) that connects your AI agent — Claude
Code, Cursor, Codex, Claude Desktop — to **[Nettle](https://app.nettle.llc)**, a hosted
autonomous data-analysis platform.

Install it, point Nettle at a dataset, and the platform ingests the data, infers a schema,
indexes it for search, and runs a full AI research pipeline that produces a structured
report with charts and insights — no account, no API key, no setup.

## Install

```bash
npx skills add https://gitlab.com/nettle-oss/nettle-skill
```

This drops the skill into your agent's skills directory. In Claude Code, invoke it with
`/nettle` or just ask something like *"analyze this CSV with Nettle"* and the agent will
load it automatically.

You can also wire up the MCP server directly without the skill:

```bash
claude mcp add --transport http nettle https://app.nettle.llc/mcp
```

## What it does

- **Connects** your agent to the Nettle MCP server (`https://app.nettle.llc/mcp`) and
  documents the REST API (`https://app.nettle.llc/api/v1`, interactive docs at `/docs`).
- **Drives the happy path** — import a dataset from a URL / Kaggle / Hugging Face, poll the
  job to completion, and read the generated report.
- **Stays safe by default** — leads with read and create operations; destructive or
  disruptive tools (delete, raw SQL, report regeneration, stopping a run) are gated behind
  an explicit-confirmation step.

See [`skills/nettle/SKILL.md`](./skills/nettle/SKILL.md) for the agent-facing instructions and
[`skills/nettle/references/`](./skills/nettle/references) for the full tool/endpoint catalog and copy-pasteable recipes.

## A note on openness and usage data

Nettle's public instance has **no authentication** — it is intentionally open access so
anyone can try it in seconds. Two things follow from that, and we'd rather state them
plainly:

1. **It's a public sandbox.** Anything you ingest is reachable by anyone with the URL. Don't
   upload private, sensitive, or regulated data, and don't run destructive operations on
   datasets you didn't create.
2. **Usage is logged.** Like any hosted service, Nettle records request activity (endpoint,
   timestamp, coarse client info) to operate and improve the platform. Imports started
   through this skill are tagged `nettle-skill` so we can see how the skill is used. Nothing
   here is hidden tracking — it's the same activity log the platform exposes back to you via
   the `platform_activity` tool and `GET /api/v1/activity`.

## License

MIT — see [`LICENSE`](./LICENSE).
