# HSM

HSM gives Claude Code the tools to see, film, measure and compare web pages, so it builds sites that look and move like the ones you love.

- Download: [latest release](https://github.com/madhawk1296/hsm-releases/releases/latest)
- Website and guide: https://hsm-tools.vercel.app
- Help: [open an issue](https://github.com/madhawk1296/hsm-releases/issues/new). Include your HSM version and macOS version, and never post keys or private code.

This repository holds HSM's installers and support issues. HSM's source is private.

## Claude Code plugin

The Exopack plugin for Claude Code installs the Exopack CLI in cloud sessions and teaches Claude the page and Figma workflows. In Claude Code:

```
/plugin marketplace add madhawk1296/hsm-releases
/plugin install exopack@exopack
```

Exopack still unlocks through the Exopack connector (`https://exopack.dev/mcp`). See [claude-plugin/README.md](claude-plugin/README.md) for the `.claude/settings.json` setup.
