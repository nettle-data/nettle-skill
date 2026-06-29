# Nettle REST API

Base URL: `https://app.nettle.llc/api/v1` · No auth required · Full interactive schema:
`https://app.nettle.llc/docs` (Swagger) and `https://app.nettle.llc/openapi.json`.

Always send `User-Agent: nettle-skill/1.0` so calls are attributable in the activity log.
Long-running operations (import, analyze) return `202 Accepted` with a `job_id` immediately;
poll the job endpoints for progress.

## Health

```bash
curl https://app.nettle.llc/health
```

## Datasets

| Method · Path | Purpose |
| --- | --- |
| `GET /api/v1/datasets` | List all datasets. |
| `GET /api/v1/datasets/{id}` | Dataset detail (status, tables, relationships). |
| `GET /api/v1/datasets/{id}/preview` | Preview before ingest completes. |
| `GET /api/v1/datasets/{id}/catalog` | Catalog detail (current batch + tables). |
| `GET /api/v1/datasets/{id}/logs` | Ingestion event log. |
| `POST /api/v1/datasets/{id}/cancel` | ⚠️ Stop the dataset's in-flight ingest/analysis at the next checkpoint → "Stopped" (not "Failed"). No data deleted; idempotent. |
| `DELETE /api/v1/datasets/{id}` | ⚠️ Soft-delete a dataset. |

### Import from a URL (Kaggle / Hugging Face / HTTP)

```bash
curl -X POST https://app.nettle.llc/api/v1/datasets/import/url \
  -H 'Content-Type: application/json' \
  -H 'User-Agent: nettle-skill/1.0' \
  -d '{
        "url": "https://people.sc.fsu.edu/~jburkardt/data/csv/airtravel.csv",
        "run_research": true,
        "style": "executive",
        "intent": ""
      }'
# → 202 { "dataset_id": "d_…", "job_id": "j_…", "log_url": "/api/v1/jobs/j_…/logs", "message": "…" }
```

Request body fields: `url` (required), `run_research` (default `true`),
`style` (`executive` | `technical`), `intent` (optional focus),
`initiated_by_ip` / `initiated_by_geo` (optional, client-resolved attribution).

## Jobs

| Method · Path | Purpose |
| --- | --- |
| `GET /api/v1/jobs/{job_id}` | Job status + progress. |
| `GET /api/v1/jobs/{job_id}/logs` | Job log entries. |
| `POST /api/v1/jobs/{job_id}/cancel` | ⚠️ Stop a specific in-flight job at the next checkpoint → "Stopped". Idempotent. |

A cancel returns `{ dataset_id, job_id, outcome, job_status, message }`, where `outcome` is
`stopping` | `already_terminal` | `not_running` (a stop of an already-finished or idle job is
a no-op, not an error).

## Analysis & reports

| Method · Path | Purpose |
| --- | --- |
| `POST /api/v1/datasets/{id}/analyze` | Trigger deep research (async job). |
| `GET /api/v1/datasets/{id}/reports` | List reports for a dataset. |
| `GET /api/v1/reports/{report_id}` | Full report content. |
| `GET /api/v1/reports/{report_id}/download` | Download the full report. |

## Search

| Method · Path | Purpose |
| --- | --- |
| `GET /api/v1/search?q=…` | Global full-text search. |
| `GET /api/v1/search/engines` | Available search engines. |
| `POST /api/v1/datasets/{id}/search` | Per-dataset search. |

## Query

| Method · Path | Purpose |
| --- | --- |
| `POST /api/v1/datasets/{id}/query` | Save & run a query. |
| `GET /api/v1/datasets/{id}/queries` | Saved query history. |
| `POST /api/v1/datasets/{id}/duckdb/query` | ⚠️ Execute raw DuckDB SQL. |

## Activity (usage log)

```bash
# All activity tagged from this skill:
curl 'https://app.nettle.llc/api/v1/activity?q=nettle-skill'
```

| Method · Path | Purpose |
| --- | --- |
| `GET /api/v1/activity` | Paginated activity rows (filters: `category`, `q`, `since`, `until`, `status`, `after`, `limit`). |
| `GET /api/v1/activity/{row_id}` | One activity row. |

⚠️ = mutating or destructive on this open instance — see `SKILL.md` §5 and confirm with the
user first.
