---
name: serve
description: Use when the user wants to serve an existing app or files through a temporary preview link, not to run a local-only server.
---

# Serve

Use a [Cloudflare Quick Tunnel](https://developers.cloudflare.com/tunnel/get-started/quick-tunnels/). Stop and explain if Quick Tunnels are unavailable, the user wants local access only or the app requires server-sent events.

## Prepare

Serve only the requested app, build, folder or file and required assets on `127.0.0.1`. If missing, ask for it. Never substitute a parent folder or another build. Prefer the project’s preview method. Reuse a matching server; leave unrelated processes alone.

Check the local URL for unintended files, routes, credentials and actions that change data. If the preview is sensitive or you’re unsure what it exposes, explain the risk and get confirmation before opening the tunnel. If access must expire, arrange automatic shutdown first or stop.

## Share

- **Public by default:** `cloudflared tunnel --url <local-url>`. Anyone with the link can view it.
- **Private content or restricted audience:** Stop unless `cloudflared` supports `--allowed-mail` and viewers can sign in through a browser. Add `--allowed-mail <email>` for each approved viewer. If no viewers are specified, use `git config --global --get user.email`. If it doesn’t give one address that can receive a PIN, ask for one. Never fall back to public access.

Verify the `trycloudflare.com` link and access settings. For public previews, check the content. For protected previews, confirm anonymous access is blocked. If you can’t confirm the requested restrictions, stop the tunnel you started immediately and report the failure without sharing the link. Otherwise ask an approved viewer to test sign-in with the emailed PIN.

When sharing, give the direct link, who can use it and what’s unverified. Explain how to end sharing by stopping `cloudflared` and how to stop any server you started.
