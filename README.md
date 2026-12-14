# stack-code-server

[code-server](https://github.com/coder/code-server) runs VS Code in your
browser as a stack for
[homelab-ngx](https://github.com/homelab-ngx/homelab-ngx).

The stack uses the standalone release from code-server. On first use,
the editor opens `/var/lib/code-server/workspace`. The terminal runs as
the `code-server` user inside the stack and includes Git. The stack
mounts no folders from the host or other stacks.

Stop the stack before backing up its folder so the editor closes its
settings databases and the terminal stops writing files.

## Who can use the editor

By default, anyone who can reach the route can edit your files and run
commands in the terminal. Use it without a password only on a network
where you trust everyone with that access.

Set the `PASSWORD` secret to require a password. Everyone who signs in
shares the same workspace and settings. Restart the stack after you set,
change or remove the password.

## Getting started

1. Run `homelab stacks add github:homelab-ngx/stack-code-server` or choose
   code-server under Add a stack on the dashboard.
2. On the stack's page, set `PASSWORD` if you want to require it.
3. Approve the route and start the stack.
4. Open `https://code.<your domain>`. Upload files to the workspace or clone
   a repository in the terminal.

<!-- manifest:start -->
<!-- Made from homelab-stack.json. Change the manifest, not these lines. -->

Edit files and run a terminal in the browser, with a workspace inside the stack.

## Services

- [code-server](https://github.com/coder/code-server) (`code-server.service`): VS Code in the browser.

## Grants

You approve each of these before the stack starts.

- Route: `code.<your domain>` to port 8080 in the stack.

## Variables

| Name | Kind | Required | Default | Description |
| --- | --- | --- | --- | --- |
| `PASSWORD` | secret | no |  | Password to open the editor. Leave it unset to open the editor without signing in. |

## Backup

The stack recommends these folders. None is backed up until you add it to a backup.

- Workspace and editor settings: `/var/lib/code-server` in the stack.
  - Without `/.cache/**`. The editor rebuilds its cache.
  - Without `/.local/share/code-server/coder-logs/**`. Server logs.
  - Without `/.local/share/code-server/logs/**`. Editor logs.

## Health

An update is kept when all of this holds, and rolled back when it does not.

- `code-server.service` is active.
- Port 8080 answers at `/healthz`.

Manifest version 1.1, built with nixpkgs `nixos-unstable`. Runs on [homelab-ngx](https://github.com/homelab-ngx/homelab-ngx).

<!-- manifest:end -->

## License

MIT, see [LICENSE](LICENSE).
