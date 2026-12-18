# Exopack plugin for Claude Code

Makes Exopack ready in Claude Code without asking each session to set it up.

- `hooks/hooks.json` + `scripts/ensure-exopack.sh`: on session start, on Linux, installs the Exopack CLI in the background if it is missing (the public installer from this repository's releases, no licence). Does nothing on macOS. Never fails the session.
- `skills/see-page`: how to look at, check and measure pages with `exopack`, and how to unlock it.
- `skills/figma-to-site`: building a page from a Figma file, with what works on Linux today.

The plugin holds no licence. Exopack unlocks through the Exopack connector on claude.ai (`https://exopack.dev/mcp`): the skill tells Claude to call its `setup` tool once per cloud session when `exopack status` says it isn't active.

## Install

In Claude Code (or from a shell: `claude plugin marketplace add madhawk1296/hsm-releases`, then `claude plugin install exopack@exopack`):

```
/plugin marketplace add madhawk1296/hsm-releases
/plugin install exopack@exopack
```

Or for everyone working on a repository, in its `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "exopack": { "source": { "source": "github", "repo": "madhawk1296/hsm-releases" } }
  },
  "enabledPlugins": { "exopack@exopack": true }
}
```

Set `EXOPACK_PLUGIN_AUTOINSTALL=0` to stop the hook from installing.

## Test locally

From a checkout of this repository:

```sh
claude plugin validate --strict .
claude plugin validate --strict ./claude-plugin
claude --plugin-dir ./claude-plugin
```
