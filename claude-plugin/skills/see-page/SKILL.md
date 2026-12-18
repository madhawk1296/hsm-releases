---
name: see-page
description: Look at, check or measure a web page with Exopack, the way a visitor sees it - screenshots at any width, the page's text and structure, exact CSS numbers, clicks and hovers, motion and video, and a diff against a reference page. Use whenever you need to see a page you are building or another site, check a UI change, test a page at phone widths, copy a site or effect, or QA a site before saying it is done.
---

# See a page with Exopack

Exopack opens pages in a real browser and gives you pictures and numbers. In a Claude Code cloud session (Linux) you use it through the `exopack` command. On a Mac it is the Exopack app, and the same tools are MCP tools (`screenshot`, `inspect`, ...); call those instead of the command.

## 1. Get it ready (once per session, Linux)

1. Make sure the command is installed. The plugin starts the install when the session starts; this waits for it, or installs now:

   ```sh
   sh "${CLAUDE_PLUGIN_ROOT}/scripts/ensure-exopack.sh" --wait
   ```

   It prints the path of the command. If `exopack` isn't on the PATH, use `~/.exopack/bin/exopack`.

2. Run `exopack status`. If `"active": true`, go to step 2 below.
3. If it isn't active, Exopack is locked on this machine. Call the Exopack connector's `setup` tool (from the user's claude.ai connector, often shown as `mcp__Exopack__setup` or similar) and run the commands it returns with your shell tool right away. They write the user's licence; the download is skipped because the plugin already installed Exopack. Then run `exopack status` again.
   - If `setup` says the subscription isn't active, give the user the link it returns, and call `setup` again once they say they have subscribed. New users get a 14-day free trial automatically.
   - If there is no Exopack connector in this session, stop and ask the user to add it once: open https://claude.ai/settings/connectors, choose Add custom connector, name `Exopack`, URL `https://exopack.dev/mcp`, Connect and sign in with Google, then start a new cloud session. Don't try to get a licence any other way.

On a Mac, if the Exopack MCP tools aren't there, read https://exopack.dev/agents.md and offer to install it; don't install without the user's yes.

## 2. Use it

```sh
exopack tools                     # every tool, one line each
exopack help screenshot           # a tool's options
exopack screenshot --url http://localhost:3000/
exopack screenshot --url http://localhost:3000/ --width 390 --full-page true
exopack inspect --url https://example.com
exopack interact --url http://localhost:3000/ --actions '[{"click": "text=Pricing"}, {"hover": ".plan-card"}]'
```

- Options are `--kebab-case`. Booleans take `true`. Lists and objects take JSON in single quotes. `--project` defaults to the current folder, so run it from the project root.
- Each picture is saved as a file and its path printed (`picture: .../.hsm/cli/...png`). Open it with your file-reading tool to see it; the text output alone isn't seeing the page.
- Start the dev server yourself in the background first and keep it running; Exopack doesn't start servers. `localhost` always works.
- Public sites load only if the environment's network access allows them. If one won't load, tell the user to allow its domain or set network access to Full.
- Exopack keeps its working files in `.hsm/` in the project. Never commit it; add `.hsm/` to `.gitignore` if it isn't there.
- Every tool works on Linux except `edit_image` cutout (macOS only). `view_model` returns pictures only.

## Which tool

| You want to | Call |
| :- | :- |
| See the page as a visitor does | `screenshot` (`--width 390` for a phone, `--full-page true`, `--selector`, `--scroll-to`) |
| Read its text, links and structure with selectors | `dom` |
| Get exact sizes, spacing, colors, fonts, CSS rules | `inspect` (no selector for the overview, then `--selector` for one part) |
| Click, hover, type, scroll and see what changed | `interact` with `--actions` |
| See what moves on load or scroll | `motion`; to film actions, `record`; to read the animation code, `timeline` |
| Compare your page with a reference site | `compare_page --reference <site> --url <yours>` (takes a few minutes) |
| Keep a reference site to revisit offline | `mirror` |
| Check a canvas, WebGL or cursor effect | `watch_effect`, `render_steps`, `scene` |
| Pick and install fonts or icons | `font_specimen`, `add_font`, `find_icons`, `add_icons` |

## Whole jobs: follow a method

For a whole job, read Exopack's method first and follow it step by step:

```sh
exopack method --name check-site   # QA before you say a site is done: widths 320-2560, motion, touch, errors
exopack method --name build-site   # build or redesign a site from a description or photos
exopack method --name copy-site    # rebuild a whole page like a reference
exopack method --name copy-effect  # rebuild one section, animation or effect
exopack method --name model-3d     # model a 3D object in code
```

Add `--project "$PWD"` so the method ends with what the project already has.

## Rules

- When you finish a change that can be seen, give the user the picture or clip that shows it.
- Take a reference's layout, motion, type, color and mood, never its brand: no logos, wordmarks, artwork or wording of theirs.
