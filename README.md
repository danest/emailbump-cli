# Email Bump CLI + MCP server

One binary, two ways in:

- **`emailbump`** — a CLI where every command maps to one [Email Bump](https://emailbump.com)
  REST endpoint and prints the API's JSON verbatim. Built for AI agents and
  scripts as much as for humans.
- **`emailbump mcp`** — an MCP server on stdio for Claude Desktop, Claude Code,
  Cursor, and any other Model Context Protocol client. 18 curated tools.

This repository distributes the prebuilt binaries — grab the latest from
[Releases](https://github.com/danest/emailbump-cli/releases) or use the
installer below.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/danest/emailbump-cli/main/install.sh | sh
```

Installs to `~/.local/bin` (override with `EMAILBUMP_INSTALL_DIR`). macOS
(Apple Silicon and Intel) today; Linux and Windows builds are coming.

Or download a tarball from [Releases](https://github.com/danest/emailbump-cli/releases),
extract, and put `emailbump` on your PATH.

## Auth

```bash
emailbump login
```

Your browser opens with a pairing code — click **Authorize** and choose the
key's scope: **one project** (works only there) or **all access** (provisions
workspaces/projects and can act in any project you admin — name it with
`--project <uuid>` on project commands). The credential is stored in
`~/.config/emailbump/credentials.json` (0600). Run `emailbump login` again any
time to switch project or scope, `emailbump whoami` to see what's stored, and
`emailbump logout` to remove it.

For CI and servers, set `EMAILBUMP_API_KEY` (create a key in the dashboard
under **Settings → API keys**) — the env var always takes precedence.

## CLI quickstart

```bash
emailbump limits
emailbump emails:send --from 'Acme <hi@updates.acme.com>' --to you@example.com \
  --subject 'Your receipt' --html '<p>Thanks, {{ contact.first_name }}!</p>'
emailbump contacts:list --search jane
emailbump campaigns:create --data '{"name":"Launch","subject":"We are live","segment_id":"...","html":"<p>...</p>"}'
emailbump campaigns:send <id>          # shows the campaign and refuses — review first
emailbump campaigns:send <id> --yes    # actually sends
emailbump api GET /v1/limits           # escape hatch for any endpoint
```

Conventions:

- Output is always JSON (pretty-printed) — pipe it to `jq` or let your agent
  parse it. Errors go to stderr as JSON with the HTTP status.
- Anything irreversible (sends, deletes) requires `--yes`. Without it the
  command prints a `confirmation_required` envelope and exits with code 3;
  `campaigns:send` additionally fetches the campaign so you can review the
  audience, subject, and from address before confirming.
- `--data '{json}'` carries request bodies; convenience flags override its
  fields where both exist.
- `--base-url` / `EMAILBUMP_BASE_URL` override the API host (defaults to
  `https://emailbump.com/api`).

Run `emailbump --help` for the full command list: contacts, events, campaigns
(including A/B variants and winner selection), lists, segments, templates, and
the management surface (workspaces, projects, domains, project keys).

## MCP server

```bash
emailbump mcp
```

Claude Code:

```bash
emailbump login && claude mcp add emailbump -- emailbump mcp
```

Claude Desktop (`claude_desktop_config.json`) and Cursor (`.cursor/mcp.json`):

```json
{
  "mcpServers": {
    "emailbump": {
      "command": "emailbump",
      "args": ["mcp"]
    }
  }
}
```

(After `emailbump login`, no `env` block is needed; add
`"env": { "EMAILBUMP_API_KEY": "ebk_..." }` to pin a specific key.)

Tools: `send_email`, `get_limits`, `list_contacts`, `create_contact`,
`get_contact`, `update_contact`, `subscribe_contact`, `unsubscribe_contact`,
`track_event`, `list_campaigns`, `create_campaign`, `get_campaign`,
`update_campaign`, `send_campaign`, `get_ab_results`, `list_lists`,
`list_segments`, `list_templates`.

Guardrails are built in, not just documented: `send_campaign` requires
`confirm: true` and first returns the campaign for human review; consent-
sensitive tools carry explicit warnings; there are no delete tools on the MCP
surface at all.

## Related

- [Agent skills](https://github.com/danest/emailbump-skills) — SKILL.md files
  that teach coding agents these workflows (`npx skills add danest/emailbump-skills`).
- [Email Bump for agents](https://emailbump.com/agent-skills) — the full
  agent-ready surface: skills, CLI, MCP, llms.txt, and Markdown docs.
- [API reference](https://emailbump.com/docs/api-reference) — the REST API this
  binary wraps.
