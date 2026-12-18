---
name: figma-to-site
description: Build a web page from a Figma design so it matches at every width and in every state, or update a built page after its design changed, using Exopack's read_figma and compare_figma. Use whenever the user gives a figma.com link or a .exopack.zip or .figma.json export, or says implement, build, code or match this design or frame.
---

# Build a site from a Figma file

The goal is a page that is the design, measured, not one that looks close. Exopack reads the whole Figma file (every frame and width, component states, prototype reactions, fonts, variables and modes, the real images and icons) with `read_figma`, and scores your page against it with `compare_figma`.

## 1. Find out where the Figma tools are

- **Mac, Exopack app**: the `read_figma` and `compare_figma` MCP tools are there. Call the `method` tool with `match-figma` and the project path, and follow it.
- **Linux (cloud session)**: get Exopack ready first, as in the `see-page` skill (`sh "${CLAUDE_PLUGIN_ROOT}/scripts/ensure-exopack.sh" --wait`, then `exopack status`, then the connector's `setup` if it isn't active). Then check whether this build has the Figma tools:

  ```sh
  exopack help read_figma
  ```

  - If it prints the tool's options: run `exopack method --name match-figma --project "$PWD"` and follow it, calling each tool as `exopack read_figma --link '<figma link>' --assets public/figma` and `exopack compare_figma --url http://localhost:3000/`.
  - If it says `no tool named read_figma`: this Linux build doesn't have the Figma tools yet (they ship in the Mac app). `exopack tools` may still list `figma` and `compare_figma`; they don't run. Tell the user that in one line, and offer the two ways on: do the Figma build on their Mac with the Exopack app, or build here from the design without measuring it (step 2).

## 2. Building here without the Figma tools

Only if the user says yes to it:

1. Ask for what Exopack would have read: a picture of each frame at each width it is drawn at, the exact text, the font names and the colors, and the images and icons exported from Figma. If the project has a `FIGMA_TOKEN` and the user wants it, you may read the file with Figma's REST API yourself.
2. Build it the way the match-figma method does:
   - Fonts first: install each free font at the exact weights with `exopack add_font`. For a commercial font, use the closest free one and tell the user which one stands in.
   - Colors and type styles in CSS custom properties, named as in the file.
   - Each auto-layout row or column becomes flex with its gap and padding, each grid a grid. Use the numbers as given: 15px stays 15px.
   - One page for all widths, switching layout with media queries where the frames differ. Never one copy per width.
   - Every state the design draws (hover, focus, pressed, open, disabled, error) with real links, buttons and inputs.
   - The design's own words, pictures and SVGs, exactly. Don't redraw icons.
   - `-webkit-font-smoothing: antialiased` on the body, `box-sizing: border-box`, exact line heights.
3. Check with what does run here: `exopack screenshot --url <yours> --width <frame width>` at each drawn width and at 375, open each picture and the user's frame picture side by side, and fix what differs from the top down. `exopack inspect --url <yours> --selector <part>` gives the exact numbers of your page to compare with the file's. Then follow `exopack method --name check-site`.
4. Tell the user plainly that the page was checked by eye against pictures, not scored against the file, and list what you could not check (states, prototype reactions, modes, widths with no frame).

## Done when

- With the Figma tools: the last `compare_figma` run was after your last edit, and everything it still lists is explained to the user in a line each. Say how many pixels still differ at each width instead of calling it pixel-perfect.
- Without them: the user has the screenshots at each drawn width and at 375, and the list of what wasn't checked.
- Either way: the user knows each commercial font that has a free stand-in.
