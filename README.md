# ayu-modern-dark-theme

[![CI](https://github.com/Velnbur/ayu-modern-dark-theme/actions/workflows/ci.yml/badge.svg)](https://github.com/Velnbur/ayu-modern-dark-theme/actions/workflows/ci.yml)

A dark Emacs theme based on the **current** [ayu](https://github.com/ayu-theme/ayu-colors)
"dark" palette (`themes/dark.yaml`). The older palette is still used by
ayu-vim and the MELPA `ayu-theme`; this theme follows the current one.

- The background is darker than upstream (`#0a0c10`, close to black like
  Zed's dark themes) and keeps ayu's faint blue tint.
- Upstream sets some colours with alpha (selection, line numbers, indent
  guides, diff backgrounds). Emacs faces have no alpha, so the theme blends
  these colours against the background they sit on when it loads.
- It is tuned for tree-sitter modes (`treesit-font-lock-level` 4) and also
  covers the classic font-lock faces.
- It covers built-in UI, completion (vertico, orderless, marginalia, consult,
  company), which-key, flycheck/flymake/eglot, diff and magit, org, dired,
  compilation, whitespace, tab-bar, ansi-color and vterm, and nano-modeline.

Requires Emacs 29.1 or newer.

## Installation

### `use-package` with `:vc` (Emacs 30+)

```elisp
(use-package ayu-modern-dark-theme
  :vc (:url "https://github.com/Velnbur/ayu-modern-dark-theme" :rev :newest)
  :config
  (load-theme 'ayu-modern-dark t))
```

On Emacs 29, use `M-x package-vc-install RET https://github.com/Velnbur/ayu-modern-dark-theme`.

### Manually

Put `ayu-modern-dark-theme.el` in a directory that is on `custom-theme-load-path`
(for example `custom-theme-directory`, which defaults to `~/.emacs.d/`), then:

```elisp
(load-theme 'ayu-modern-dark t)
```

### Nix

The flake has a package that you can add to `emacsWithPackages`:

```nix
(pkgs.emacsPackagesFor pkgs.emacs).emacsWithPackages (epkgs: [
  inputs.ayu-modern-dark-theme.packages.${system}.default
])
```

## Customization

| Option                                       | Default    | Description                                                              |
|----------------------------------------------|------------|--------------------------------------------------------------------------|
| `ayu-modern-dark-modeline-status`            | `accent`   | Background of the nano-modeline status block (palette name or `"#hex"`). |
| `ayu-modern-dark-modeline-status-foreground` | `nil`      | Foreground of that block. `nil` uses the editor background.              |

Palette names are `accent`, `keyword`, `func`, `entity`, `tag`, `string`,
`regexp`, `markup`, `constant`, `special` and `operator`. Set the options
**before** you load the theme, or reload the theme after you change them.

```elisp
(setq ayu-modern-dark-modeline-status 'entity)
(load-theme 'ayu-modern-dark t)
```

## Development

You need GNU Make and Emacs 29.1 or newer. `make` installs package-lint from
MELPA into `./.deps`, so your own `~/.emacs.d` is left alone. With Nix, run
`nix develop` (or `nix-shell`) to get a shell that has everything installed.
That shell works offline.

| Command             | What it does                                                         |
|---------------------|----------------------------------------------------------------------|
| `make` / `make ci`  | Everything CI runs: lint, byte-compile, tests                        |
| `make lint`         | checkdoc + package-lint on the theme, and the indentation check on all Elisp |
| `make compile`      | Byte-compile with warnings treated as errors                         |
| `make test`         | Run the ERT suite in `test/`                                         |
| `make indent`       | Re-indent all Elisp files the way Emacs does                         |
| `make preview`      | Open `emacs -Q` with the theme loaded from this checkout             |
| `make clean`        | Remove `.elc` files (`make distclean` also removes `.deps`)          |
| `nix flake check`   | Run `make ci` in a sandbox with nixpkgs' Emacs                       |

Pass `EMACS=/path/to/emacs` to any target to test a different Emacs build.

### Workflow for changing faces

1. Run `make preview`. It opens the theme source next to `list-faces-display`.
2. Edit `ayu-modern-dark-theme.el`, then run `M-x ayu-modern-dark-preview-reload`.
3. Run `make` before you open a PR. CI runs the same checks on Emacs 29.1,
   29.4, 30.1 and a snapshot build, and also runs `nix flake check`.

When you add a face, put it in the section for its package and take its colours
from the palette in the `let*` at the top. The tests check that every colour
the theme emits is a `#rrggbb` string, that no face is defined twice, and that
every face uses only known attributes.

## Credits

The palette comes from [ayu-colors](https://github.com/ayu-theme/ayu-colors)
(MIT) by Ike Ku and contributors.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
