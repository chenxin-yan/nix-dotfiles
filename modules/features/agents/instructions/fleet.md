# Fleet

Edit the fleet’s Nix configuration in `@dotfiles@`. Hostnames are also flake targets.

From a workstation, use `ssh <hostname>` to reach another machine. The login and SSH keys are already configured. If SSH can’t verify a host’s identity, stop on that host and report the problem. Don’t bypass verification or replace a trusted key to retry.

@hosts@
