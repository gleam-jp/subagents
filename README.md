<div align="center">

![Last commit](https://img.shields.io/github/last-commit/gleam-jp/subagents?style=flat-square)
![Repository Stars](https://img.shields.io/github/stars/gleam-jp/subagents?style=flat-square)
![Issues](https://img.shields.io/github/issues/gleam-jp/subagents?style=flat-square)
![Open Issues](https://img.shields.io/github/issues-raw/gleam-jp/subagents?style=flat-square)
![Bug Issues](https://img.shields.io/github/issues/gleam-jp/subagents/bug?style=flat-square)

<img src="https://emoji2svg.deno.dev/api/🤖" alt="eyecatch" height="100">

# subagents

A Gleam CLI tool for managing Claude Code agent files.

</div>

<div align="center">

</div>

## 🚀 How to use

```bash
# Copy a single agent file
gleam run -- gleam-pro

# Copy multiple agent files at once
gleam run -- gleam-pro typescript-pro

# Show help message
gleam run
```

## ⬇️ Install

### From Source

```sh
git clone https://github.com/gleam-jp/subagents.git
cd subagents
gleam build
```

## ⛏️ Development

```sh
# Build the project
gleam build

# Run tests
gleam test

# Format code
gleam format

# Run the CLI
gleam run -- <agent-name>
```
## 🧩 Dependencies

- [gleam_stdlib](https://github.com/gleam-lang/stdlib) - Standard library
- [glap](https://hexdocs.pm/glap/) - Command-line argument parser
- [simplifile](https://hexdocs.pm/simplifile/) - File operations
- [argv](https://hexdocs.pm/argv/) - Command-line arguments
- [filepath](https://hexdocs.pm/filepath/) - Path manipulation
- [snag](https://hexdocs.pm/snag/) - Error handling
- [shellout](https://hexdocs.pm/shellout/) - Shell operations
- [xdgleam](https://hexdocs.pm/xdgleam/) - XDG Base Directory
