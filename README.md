# Homebrew packages by Arsslensoft

[Homebrew](https://brew.sh) packages for macOS and Linux.

| Package | What it is |
|---|---|
| `klavidor-server` | [Klavidor Server](https://github.com/Arsslensoft/Klavidor-Server): a self-hosted, end-to-end encrypted server and web vault for the Klavidor password manager |

## Install Klavidor Server

```sh
brew install arsslensoft/tap/klavidor-server
brew services start klavidor-server
```

1. Get the setup code: `grep "setup code" "$(brew --prefix)/var/log/klavidor-server.log" | tail -1`
2. Open <http://localhost:8080> on the same computer, type the code and make the first account.

The settings are in `$(brew --prefix)/etc/klavidor-server/kemlock.toml` and the data in
`$(brew --prefix)/var/klavidor-server`. After you change a setting, run
`brew services restart klavidor-server`.

**Other devices need HTTPS.** Put a reverse proxy in front of the server and set `domain` to its address
before you make accounts: a later change signs every device out. See
[the self-hosting guide](https://github.com/Arsslensoft/Klavidor-Server/blob/main/docs/self-hosting.md#reverse-proxies).

**Back up `server.key` apart from the rest of the data.** If it is lost, people can't sign in any more.

The project has had no independent security audit yet, and parts of its code are written with AI tools.

## Update

```sh
brew upgrade klavidor-server
brew services restart klavidor-server
```

Report a problem in the [Klavidor Server issues](https://github.com/Arsslensoft/Klavidor-Server/issues).
