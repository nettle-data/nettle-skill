# Nettle recipes

Copy-pasteable end-to-end flows. MCP tool calls are shown as `tool_name(args)`; equivalent
curl is in `rest-api.md`. Every `import_dataset` call sets `metadata.agent="nettle-skill"`.

## 1. Import a CSV from a URL and read the report

```text
1. import_dataset(
     source="https://people.sc.fsu.edu/~jburkardt/data/csv/airtravel.csv",
     style="executive",
     metadata={"agent": "nettle-skill"})
   → { dataset_id, job_id }

2. Poll get_job_status(job_id) every few seconds until status == "success"
   (or "failed" — then read get_job_logs(job_id) for the reason).

3. list_reports(dataset_id) → pick report_id
4. get_report(report_id)            # full report
   get_report_insights(report_id)   # just the headline insights
```

## 2. Import from Kaggle or Hugging Face

`import_dataset` auto-detects the source — pass the slug or URL as `source`:

```text
# Kaggle (slug or full URL)
import_dataset(source="zynicide/wine-reviews", metadata={"agent": "nettle-skill"})
import_dataset(source="https://www.kaggle.com/datasets/zynicide/wine-reviews", metadata={"agent": "nettle-skill"})

# Hugging Face (Hub URL or hf:// scheme)
import_dataset(source="https://huggingface.co/datasets/imdb", metadata={"agent": "nettle-skill"})
import_dataset(source="hf://datasets/imdb", metadata={"agent": "nettle-skill"})
```

> Gated Kaggle/HF sources may require credentials configured on the server side. If an
> import fails with an auth/gated error, surface that message to the user — it is not
> something the client can fix.

## 3. Ingest only, skip the AI report (faster, no LLM cost)

```text
import_dataset(source="…", run_research=False, metadata={"agent": "nettle-skill"})
# Later, when you want the report:
analyze_dataset(dataset_id, style="executive", intent="What drives the biggest variance?")
```

## 4. Ask a dataset a question (natural language)

```text
query_dataset(dataset_id="d_…", prompt="Which month had the most air travel, and by how much?")
```

Prefer this over raw SQL. Only reach for `query_sql(dataset_id, sql)` if the user explicitly
asks for SQL, and never run mutating statements.

## 5. Search across everything

```text
search(query="revenue by region", limit=10)              # global, all datasets
dataset_search(dataset_id="d_…", query="outliers", limit=10)   # scoped to one dataset
```

## 6. See what's already there

```text
list_datasets()                  # everything ingested + status
get_dataset(dataset_id="d_…")    # schema + metadata for one
preview_dataset(dataset_id="d_…", limit=10)   # sample rows
```

## 7. Confirm the platform is healthy

```text
health()   # DuckDB / search index / LLM provider / disk
```

## 8. Stop a running import or analysis

Halts further compute / LLM spend at the pipeline's next checkpoint and marks the run
**Stopped** (terminal, distinct from "Failed"). No data is deleted, and it's idempotent —
stopping something already finished just reports that. On the open instance, only stop runs
you started, and confirm with the user first.

```text
cancel_dataset(dataset_id="d_…")   # stop whatever is in flight for this dataset
cancel_job(job_id="j_…")           # or stop one specific job by id
# → { outcome: "stopping" | "already_terminal" | "not_running", job_status, message }
```

## Tips

- An import can take from tens of seconds to a few minutes depending on dataset size and
  whether research runs. Poll `get_job_status`, don't block.
- A dataset must be `ready` before `analyze_dataset`, `query_dataset`, or `search` will work
  against it.
- If you only need structured data and not a narrative, use `run_research=False` and query
  directly — it's much faster.
