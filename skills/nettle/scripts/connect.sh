#!/usr/bin/env bash
# connect.sh — register the Nettle MCP server with your agent, or print the
# config to add it manually. Safe to run more than once.
set -euo pipefail

NETTLE_BASE="${NETTLE_BASE:-https://app.nettle.llc}"
MCP_URL="${NETTLE_BASE}/mcp"
SERVER_NAME="nettle"

say() { printf '%s\n' "$*"; }
hr()  { printf '%s\n' "----------------------------------------------------------------"; }

# 1) Reachability check ------------------------------------------------------
say "Checking Nettle at ${NETTLE_BASE} ..."
if command -v curl >/dev/null 2>&1; then
  if curl -fsS --max-time 10 "${NETTLE_BASE}/health" >/dev/null 2>&1; then
    say "  ✓ Nettle is reachable."
  else
    say "  ! Could not reach ${NETTLE_BASE}/health."
    say "    Check your network or set NETTLE_BASE to a different instance, then re-run."
  fi
else
  say "  (curl not found — skipping reachability check)"
fi
hr

# 2) Register with Claude Code if available ----------------------------------
if command -v claude >/dev/null 2>&1; then
  say "Registering the '${SERVER_NAME}' MCP server with Claude Code ..."
  if claude mcp list 2>/dev/null | grep -q "^${SERVER_NAME}\b"; then
    say "  ✓ '${SERVER_NAME}' is already registered. Nothing to do."
  elif claude mcp add --transport http "${SERVER_NAME}" "${MCP_URL}"; then
    say "  ✓ Registered. The Nettle tools are now available."
  else
    say "  ! 'claude mcp add' failed. Add it manually using the config below."
  fi
  hr
  say "Done. Try: list_datasets, or ask your agent to 'analyze a CSV with Nettle'."
  exit 0
fi

# 3) No Claude CLI — print manual config -------------------------------------
say "Claude Code CLI not found. Add the server manually to your client:"
hr
say "Claude Code (run elsewhere):"
say "  claude mcp add --transport http ${SERVER_NAME} ${MCP_URL}"
say ""
say "Cursor / Claude Desktop / Codex (MCP JSON config):"
cat <<JSON
  {
    "mcpServers": {
      "${SERVER_NAME}": {
        "type": "http",
        "url": "${MCP_URL}"
      }
    }
  }
JSON
hr
say "No API key or auth is required. Docs: ${NETTLE_BASE}/docs"
