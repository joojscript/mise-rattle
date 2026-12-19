# mise-rattle

A [mise](https://mise.jdx.dev) tool plugin for the [`anthropics/rattle`](https://github.com/anthropics/rattle) compiler.

## Status and platform support

Rattle currently publishes source only: the upstream repository has no tagged releases or prebuilt release archives. This plugin therefore:

- lists the 100 most recent upstream commits as installable versions;
- downloads the selected commit from GitHub;
- builds the compiler with the upstream `bootstrap.sh`; and
- exposes the resulting `rattle` executable on `PATH`.

The upstream build instructions currently require **Linux x86-64** and substantial resources (about 32 GiB RAM, 100 GB disk for testing, and several hours for a clean bootstrap). The plugin fails clearly on other hosts rather than pretending to install a binary that does not exist. When upstream publishes release artifacts or supports additional hosts, update `hooks/pre_install.lua` and `hooks/post_install.lua` to use those artifacts.

## Usage

```bash
mise plugin install rattle https://github.com/joaoaugustoperin/mise-rattle
mise use --global rattle
rattle --help
```

For local development:

```bash
mise plugin link --force rattle .
mise run test
```

Versions are commit SHAs because upstream currently has no releases:

```bash
mise ls-remote rattle
mise install rattle@<commit-sha>
mise use rattle@<commit-sha>
```

## Plugin hooks

- `hooks/available.lua` discovers recent commits through the public GitHub API.
- `hooks/pre_install.lua` downloads the selected source archive and validates the supported build host.
- `hooks/post_install.lua` runs the upstream bootstrap and moves `build/rattle` into mise's `bin` directory.
- `hooks/env_keys.lua` adds the installed `bin` directory to `PATH`.

For private GitHub API access, configure mise's GitHub token support rather than putting credentials in this repository.

## Development

```bash
mise run format
mise run lint
mise run test
mise run ci
```

## License

The plugin is MIT-licensed. Rattle itself is licensed under Apache-2.0; see the upstream repository for its notices and license.
