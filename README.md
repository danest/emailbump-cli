# Email Bump CLI + MCP server

One binary, two ways in:

- **`emailbump`** — a CLI where every command maps to one [Email Bump](https://emailbump.com)
  REST endpoint and prints the API's JSON verbatim. Built for AI agents and
  scripts as much as for humans.
- **`emailbump mcp`** — an MCP server on stdio for Claude Desktop, Claude Code,
  Cursor, and any other Model Context Protocol client.

This repository distributes the prebuilt binaries — grab the latest from
[Releases](https://github.com/danest/emailbump-cli/releases) or use the
installer below.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/danest/emailbump-cli/main/install.sh | sh
```

Installs to `~/.local/bin` (override with `EMAILBUMP_INSTALL_DIR`). The installer supports macOS and Linux on ARM64 and x86-64. On Windows, download the x86-64 zip from Releases and add the extracted executable to your PATH.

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

## Marketing approvals

An operator must enable the workspace owner for marketing approvals. Use that owner’s all-access key in a project approved for marketing with a current owner declaration. Preview all eligible subscribers in one project or select up to 1,000 addresses.

```bash
emailbump contacts:marketing --all
emailbump contacts:marketing --email alex@example.org --email lee@example.org
```

Review the project, eligible count and active automations. Repeat the same command with `--yes` to apply the approval. **Active automations may send immediately.** With `--all`, the audience is checked again at confirmation. Only approve documented subscribers. Unsubscribes, holds, suppressions and giveaway entries without explicit marketing consent stay excluded.

The [Contacts API](https://emailbump.com/docs/contacts-api#marketing) documents the response and eligibility checks.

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

Tools include `send_email`, `get_limits`, `list_contacts`, `create_contact`,
`get_contact`, `update_contact`, `subscribe_contact`, `unsubscribe_contact`, `approve_contact_marketing`,
`track_event`, `list_campaigns`, `create_campaign`, `get_campaign`,
`update_campaign`, `send_campaign`, `get_ab_results`, `list_lists`,
`list_segments`, `list_templates`.

Use `approve_contact_marketing` with `all: true` or an `emails` array. Show the preview to the user before setting `confirm: true`. With an all-access key, pass `project_id` to select the project.

## Related

- [Agent skills](https://github.com/danest/emailbump-skills) — SKILL.md files
  that teach coding agents these workflows (`npx skills add danest/emailbump-skills`).
- [Email Bump for agents](https://emailbump.com/agent-skills) — the full
  agent-ready surface: skills, CLI, MCP, llms.txt, and Markdown docs.
- [API reference](https://emailbump.com/docs/api-reference) — the REST API this
  binary wraps.
