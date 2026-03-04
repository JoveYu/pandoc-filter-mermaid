# pandoc-filter-mermaid

A Pandoc Lua filter that converts fenced `mermaid` code blocks into rendered PNG figures using Mermaid CLI (`mmdc`).

## Features

- Detects fenced code blocks with the `mermaid` class
- Renders diagrams to PNG files through `mmdc`
- Caches generated files by content hash in `pandoc-mermaid/`
- Returns a Pandoc `Figure` with caption support

## Requirements

- [Pandoc](https://pandoc.org/) (with Lua filter support)
- [Mermaid CLI](https://github.com/mermaid-js/mermaid-cli) installed and available as `mmdc`

## Installation

Clone this repository and keep `mermaid-filter.lua` in your project, or copy the file directly into your document workspace.

## Usage

Run Pandoc with the Lua filter. You can use this repository's `README.md` directly as an example input:

```bash
pandoc input.md --lua-filter=mermaid-filter.lua -o output.docx
```

For HTML output:

```bash
pandoc input.md --lua-filter=mermaid-filter.lua -o output.html
```

## Mermaid Block Example

````markdown
```mermaid
%% title: Sample Diagram

flowchart TD
    A[Start] --> B{Any task?}
    B -->|Yes| C[Execute task]
    B -->|No| D[Wait]
    C --> E[Done]
    D --> B
```
````

The filter will:

1. Save Mermaid source to `pandoc-mermaid/mermaid-<sha1>.mmd`
2. Render image to `pandoc-mermaid/mermaid-<sha1>.png`
3. Replace the code block with a figure in the output document

## Caption and Title

Caption text is resolved in this order:

1. Code block attribute `title`
2. Mermaid header metadata (for example `%% title: ...`)
3. Code block attribute `alt`
4. Fallback: `mermaid diagram`

## Notes

- PNG files are generated with transparent background (`-b transparent`)
- If rendering fails, the filter raises an error reminding you to install or fix `mmdc`
- Cached PNG files are reused for identical Mermaid source content

