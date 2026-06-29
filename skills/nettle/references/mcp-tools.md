# Nettle MCP tool catalog

Server: `https://app.nettle.llc/mcp` (HTTP transport). Register with
`claude mcp add --transport http nettle https://app.nettle.llc/mcp`.

Tools are grouped by area. Arguments show defaults; `dataset_id` looks like `d_abc123`,
`job_id` like `j_abc123`, `report_id` like `r_abc123`. Read this file on demand — the common
tools are already summarized in `SKILL.md`.

## Datasets & ingestion

| Tool | Signature | Purpose |
| --- | --- | --- |
| `list_datasets` | `(include_deleted=False)` | List all datasets and their processing status. |
| `import_dataset` | `(source, style="executive", intent="", run_research=True, metadata=None)` | Ingest from a Kaggle slug/URL, Hugging Face URL/`hf://`, HTTP(S) URL, or local path; auto-runs research. Set `metadata.agent="nettle-skill"`. |
| `prepare_local_upload` | `(local_paths, total_size_bytes, run_research=True, style="executive", intent="")` | Get an upload recipe for files on the client machine (MCP server can't read your disk). |
| `get_dataset` | `(dataset_id)` | Full metadata + schema for one dataset. |
| `preview_dataset` | `(dataset_id, table_name="", limit=10)` | Sample rows (max 100). |
| `get_dataset_storage` | `(dataset_id)` | True on-disk footprint, per-store breakdown. |
| `get_dataset_catalog` | `(dataset_id, batch_id="")` | Catalog grouped by frontend layer. |
| `get_table_schema` | `(dataset_id, layer_id, table_id)` | Schema for one layered table. |
| `get_table_sample_data` | `(dataset_id, layer_id, table_id, limit=20)` | Sample rows for one layered table. |
| `get_table_statistics` | `(dataset_id, layer_id, table_id)` | Column statistics for one table. |
| ⚠️ `delete_dataset` | `(dataset_ids, force=False)` | Soft-delete (72h quarantine) or force-purge. **Confirm first.** |
| ⚠️ `restore_dataset` | `(dataset_id)` | Restore a quarantined dataset. |

## Jobs

| Tool | Signature | Purpose |
| --- | --- | --- |
| `get_job_status` | `(job_id)` | Status, current phase, `progress_pct`, error count, elapsed. |
| `get_job_logs` | `(job_id, after=0)` | Log entries; pass last seq to poll for new ones. |
| ⚠️ `cancel_dataset` | `(dataset_id)` | Stop the dataset's in-flight ingest/analysis at the next checkpoint → terminal **Stopped** (not Failed). No data deleted; idempotent. **Confirm first.** |
| ⚠️ `cancel_job` | `(job_id)` | Stop a specific in-flight job by id → **Stopped**. Idempotent. **Confirm first.** |

## Analysis & reports

| Tool | Signature | Purpose |
| --- | --- | --- |
| `analyze_dataset` | `(dataset_id, style="executive", intent="")` | Start (or re-run) deep research on a `ready` dataset. |
| `list_reports` | `(dataset_id)` | Reports for a dataset. |
| `get_report` | `(report_id)` | Full report content. |
| `get_report_sections` | `(report_id)` | List sections. |
| `get_report_section` | `(report_id, section_id)` | One section's content. |
| `get_report_insights` | `(report_id)` | Insights block. |
| `list_report_charts` | `(report_id)` | Charts in a report. |
| `list_report_evidence` | `(report_id)` | Evidence artifacts. |
| `get_report_evidence` | `(report_id, artifact_id)` | One evidence artifact. |
| ⚠️ `regenerate_report` | `(report_id, instructions)` | Discard and rebuild a report. **Confirm first.** |

## Search

| Tool | Signature | Purpose |
| --- | --- | --- |
| `search` | `(query, doc_type="", limit=10)` | Global full-text search across all datasets. |
| `dataset_search` | `(dataset_id, query, engine="whoosh", doc_type="", limit=…)` | Per-dataset search (whoosh / tantivy / lucene). |
| `search_engines` | `()` | Active and available search engines. |

## Query

| Tool | Signature | Purpose |
| --- | --- | --- |
| `query_dataset` | `(dataset_id, prompt, engine="auto")` | **Natural-language** question → answer. Preferred query path. |
| `list_dataset_queries` | `(dataset_id, limit=20, offset=0)` | NL query history. |
| `get_query` | `(query_id)` | One persisted query record. |
| ⚠️ `query_sql` | `(dataset_id, sql)` | Execute **raw SQL**. Use only on explicit request; never mutate. |
| ⚠️ `analytical_query` | `(dataset_id, sql)` | Raw SQL with full analytical UI payload. |

## Analytical helpers

`get_dataset_card(dataset_id)`, `inspect_columns(dataset_id, table, columns)`,
`search_rows(dataset_id, table, query)`, `get_relationships(dataset_id, table)`,
`get_gold_tables(dataset_id)`, `read_insight(dataset_id, section)`,
`recall_queries(dataset_id, hint)`.

## Insights & narratives

`get_quality_insights(dataset_id)`, `get_relationship_insights(dataset_id, table)`,
`get_topology_insights(dataset_id)`, `get_narratives(dataset_id, narrative_type)`,
`get_run_insights(dataset_id, job_id)`.

## Catalog (read-only platform view)

`catalog_list_datasets()`, `catalog_get_dataset(dataset_id, batch_id)`,
`catalog_list_batches(dataset_id)`, `catalog_get_table(dataset_id, batch_id, table_name)`,
`catalog_get_samples(dataset_id, batch_id, table_name)`,
`catalog_get_logs(dataset_id, batch_id)`.

## Exports & logs

`list_exports(dataset_id)`, `dataset_logs(dataset_id, limit, offset)`.

## System

| Tool | Signature | Purpose |
| --- | --- | --- |
| `health` | `()` | DuckDB / search / LLM provider / disk status. |
| `platform_activity` | `(category=None, q=None, since=None, until=None, status=None, after=None, limit=…)` | Query the platform's request/usage activity log. |

⚠️ = has real blast radius on this open instance. Get explicit user confirmation before
calling — see `SKILL.md` §5.
