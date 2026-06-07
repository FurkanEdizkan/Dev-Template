# Assets

Static, version-controlled project assets. Keep source files small and prefer
vector/text formats where possible so diffs stay meaningful.

| Folder         | What goes here                                            |
| -------------- | --------------------------------------------------------- |
| `logo/`        | Project logo / icon (SVG preferred, plus any PNG exports) |
| `screenshots/` | UI screenshots used in the README and docs               |
| `diagrams/`    | Architecture / flow diagrams (`.drawio`, `.svg`, source)  |

## Conventions

- **Optimize raster images** before committing (e.g. `oxipng`, `pngquant`).
- **Keep the editable source** next to exports (e.g. `flow.drawio` + `flow.svg`).
- Reference assets from docs with a relative path, e.g.
  `![logo](assets/logo/logo.svg)`.
- Large binaries (videos, multi-MB renders) don't belong in git — link them or
  use Git LFS.
