# code-anchor

`code-anchor` is an Emacs package for opening the current file location in GitHub or Sourcegraph.

It supports opening:

- the current line
- the active line range when a region is selected

## Features

- Open the current location on GitHub
- Open the current location on Sourcegraph
- Detect repository information from the current Git checkout
- Support both SSH and HTTPS Git remotes

## Requirements

- Emacs 28.1 or newer
- Git must be available in `PATH`
- The current buffer must visit a file inside a Git repository
- The repository should have `remote.origin.url` configured

## Installation

### `straight.el`

To install directly from Git:

```elisp
(straight-use-package
 '(code-anchor
   :type git
   :host github
   :repo "lixuanqi/code-anchor"))

(require 'code-anchor)
```

If you use `use-package` with `straight.el`:

```elisp
(use-package code-anchor
  :straight (:type git :host github :repo "lixuanqi/code-anchor"))
```


## Configuration

### Default host

`code-anchor-open` uses `code-anchor-preferred-host`.

```elisp
(setq code-anchor-preferred-host 'github)
```

Or:

```elisp
(setq code-anchor-preferred-host 'sourcegraph)
```

### Sourcegraph instance

By default, Sourcegraph links use:

```elisp
"https://sourcegraph.com"
```

To use a self-hosted instance:

```elisp
(setq code-anchor-sourcegraph-base-url "https://sourcegraph.example.com")
```

### Example `use-package` configuration

```elisp
(use-package code-anchor
  :straight (:type git :host github :repo "lixuanqi/code-anchor")
  :custom
  (code-anchor-preferred-host 'github)
  (code-anchor-sourcegraph-base-url "https://sourcegraph.example.com"))
```

### Example keybindings

```elisp
(use-package code-anchor
  :straight (:type git :host github :repo "lixuanqi/code-anchor")
  :bind (("C-c g o" . code-anchor-open)
         ("C-c g g" . code-anchor-open-github)
         ("C-c g s" . code-anchor-open-sourcegraph)))
```

## Commands

The package provides these interactive commands:

- `M-x code-anchor-open`
  Opens the current location using `code-anchor-preferred-host`.
- `M-x code-anchor-open-github`
  Opens the current location on GitHub.
- `M-x code-anchor-open-sourcegraph`
  Opens the current location on Sourcegraph.

If a region is active, the commands use the selected line range. Otherwise they use the current line.

## Customization

User options:

- `code-anchor-preferred-host`
- `code-anchor-sourcegraph-base-url`

You can configure them through:

- Lisp in your init file
- `M-x customize-group RET code-anchor`

## Development

Run tests with:

```sh
make test
```
