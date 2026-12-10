#!/usr/bin/env bash
# Baseline/after snapshot and diff for the update-dotfiles skill.
# Read-only; writes only to the JSON file passed to `capture`.
#
# Usage:
#   snapshot.sh capture <file.json>
#   snapshot.sh diff <before.json> <after.json>
#
# Diff line kinds (tab-separated):
#   INPUT_MOVED    name, source, old_rev, new_rev, old_path, new_path
#   INPUT_ADDED    name, source, new_rev, new_path
#   INPUT_REMOVED  name, source, old_rev, old_path
#   INPUT_PINNED   name, source, ref, rev  (tag- or rev-pinned; `just update` skips it)
#   PKG_BUMPED     pname, old_ver, new_ver, hosts
#   PKG_ADDED      pname, new_ver, hosts
#   PKG_REMOVED    pname, old_ver, hosts
#   WARN_NEW       host, message
#   WARN_GONE      host, message
#   WARN_KEPT      host, message
#   EVAL_ERROR     host, error
#
# Keep runnable by macOS /bin/bash 3.2: no mapfile, arrays, or ${var,,}.
set -euo pipefail

die() {
  printf 'snapshot: %s\n' "$*" >&2
  exit 1
}

root=$(git rev-parse --show-toplevel 2>/dev/null) || die "run inside the dotfiles repository"
cd "$root"

cmd_capture() {
  [ $# -eq 1 ] || die "usage: snapshot.sh capture <file.json>"
  local out=$1
  mkdir -p "$(dirname "$out")"

  local inputs_json hosts_tsv hosts_ndjson err_file host system kind out_json msg
  inputs_json=$(nix flake archive --json --dry-run --no-update-lock-file 2>/dev/null \
    | jq '.inputs | map_values(.path // "")') || inputs_json='{}'

  hosts_tsv=$(nix eval --no-update-lock-file --json '.#hosts' \
    --apply 'builtins.mapAttrs (_: h: h.system)' \
    | jq -r 'to_entries[] | "\(.key)\t\(.value)"' | sort)

  hosts_ndjson=$(mktemp)
  err_file=$(mktemp)
  trap 'rm -f "$hosts_ndjson" "$err_file"' RETURN

  while IFS=$'\t' read -r host system; do
    [ -n "$host" ] || continue
    case "$system" in
      *-darwin) kind=darwinConfigurations ;;
      *-linux)  kind=nixosConfigurations ;;
      *) continue ;;
    esac

    # Evaluates only systemPackages, home.packages, and warnings: skips assertions
    # and toplevel, which trigger cross-arch IFD on foreign-platform hosts.
    if out_json=$(nix eval --no-update-lock-file --json ".#$kind.$host.config" --apply 'cfg:
      let
        users = builtins.attrValues cfg.home-manager.users;
        hmPkgs = builtins.concatLists (map (u: u.home.packages) users);
        valid = builtins.filter (p: p != null && builtins.isAttrs p && p ? name);
        entry = p:
          let
            parsed = builtins.parseDrvName p.name;
            pname = if (p.pname or "") != "" then p.pname else parsed.name;
            version = if (p.version or "") != "" then p.version else parsed.version;
          in { inherit pname version; };
      in {
        pkgs = map entry (valid (cfg.environment.systemPackages ++ hmPkgs));
        warnings = cfg.warnings;
      }' 2>"$err_file"); then
      printf '%s\n' "$out_json" | jq -c --arg h "$host" '{
        host: $h,
        error: null,
        pkgs: (
          [.pkgs[] | select(.pname != "") | {pname, v: (if .version == "" then "-" else .version end)}]
          | group_by(.pname)
          | map({(.[0].pname): ([.[].v] | unique | join(","))})
          | add // {}
        ),
        warnings: ([.warnings[] | gsub("[\r\n\t]+"; " ") | gsub("^ +| +$"; "")] | unique)
      }' >> "$hosts_ndjson"
    else
      msg=$(grep -m1 -E 'error:|thrown' "$err_file" || head -n 1 "$err_file" || echo "eval failed")
      jq -nc --arg h "$host" --arg e "$msg" \
        '{host: $h, error: ($e | gsub("[\r\n\t]+"; " ")), pkgs: {}, warnings: []}' >> "$hosts_ndjson"
    fi
  done <<EOF
$hosts_tsv
EOF

  jq -n --slurpfile lock flake.lock \
    --argjson inputs "$inputs_json" \
    --slurpfile hosts "$hosts_ndjson" \
    '{lock: $lock[0], inputs: $inputs, hosts: ($hosts | map({(.host): del(.host)}) | add // {})}' \
    > "$out"
}

cmd_diff() {
  [ $# -eq 2 ] || die "usage: snapshot.sh diff <before.json> <after.json>"
  [ -f "$1" ] || die "missing $1"
  [ -f "$2" ] || die "missing $2"

  jq -rn --slurpfile b "$1" --slurpfile a "$2" '
    def inputs_map:
      . as $s | .lock.nodes.root.inputs | to_entries | map(
        .key as $name | $s.lock.nodes[.value] as $n |
        ($n.original // {}) as $o | ($n.locked // {}) as $l |
        {
          key: $name,
          value: {
            src: (if $o.type == "github" then "\($o.owner)/\($o.repo)"
                  elif $o.type == "gitlab" then "gitlab:\($o.owner)/\($o.repo)"
                  else ($o.url // $l.url // $o.type // "unknown") end),
            rev: ($l.rev // $l.narHash // ""),
            ref: ($o.ref // ""),
            pinned: (($o.rev? != null) or (($o.ref // "") | test("^v?[0-9]"))),
            path: ($s.inputs[$name] // "")
          }
        }
      ) | from_entries;

    ($b[0] | inputs_map) as $bi | ($a[0] | inputs_map) as $ai |
    ($b[0].hosts) as $bh | ($a[0].hosts) as $ah |

    [
      # 1. Flake inputs
      ((($bi | keys) + ($ai | keys)) | unique[] | . as $k |
        (if ($bi[$k] | not) then
           "INPUT_ADDED\t\($k)\t\($ai[$k].src)\t\($ai[$k].rev)\t\($ai[$k].path)"
         elif ($ai[$k] | not) then
           "INPUT_REMOVED\t\($k)\t\($bi[$k].src)\t\($bi[$k].rev)\t\($bi[$k].path)"
         elif $bi[$k].rev != $ai[$k].rev then
           "INPUT_MOVED\t\($k)\t\($ai[$k].src)\t\($bi[$k].rev)\t\($ai[$k].rev)\t\($bi[$k].path)\t\($ai[$k].path)"
         else empty end),
        (if ($ai[$k] and $ai[$k].pinned) then
           "INPUT_PINNED\t\($k)\t\($ai[$k].src)\t\(if $ai[$k].ref != "" then $ai[$k].ref else "rev" end)\t\($ai[$k].rev)"
         else empty end)
      ),

      # 2. Post-update eval errors
      ($ah | to_entries[] | select(.value.error != null) | "EVAL_ERROR\t\(.key)\t\(.value.error)"),

      # 3. Package version diffs per host, grouped when hosts share the same transition
      ([
        (($bh | keys) + ($ah | keys)) | unique[] | . as $h |
        select(($ah[$h].error // null) == null) |
        ($bh[$h].pkgs // {}) as $bp | ($ah[$h].pkgs // {}) as $ap |
        (($bp | keys) + ($ap | keys)) | unique[] | . as $p |
        if ($bp[$p] | not) then {kind: "PKG_ADDED", pkg: $p, v1: $ap[$p], v2: null, host: $h}
        elif ($ap[$p] | not) then {kind: "PKG_REMOVED", pkg: $p, v1: $bp[$p], v2: null, host: $h}
        elif $bp[$p] != $ap[$p] then {kind: "PKG_BUMPED", pkg: $p, v1: $bp[$p], v2: $ap[$p], host: $h}
        else empty end
      ] | group_by([.kind, .pkg, .v1, .v2])[] |
        (.[0]) as $g | ([.[].host] | sort | join(",")) as $hosts |
        if $g.v2 != null then "\($g.kind)\t\($g.pkg)\t\($g.v1)\t\($g.v2)\t\($hosts)"
        else "\($g.kind)\t\($g.pkg)\t\($g.v1)\t\($hosts)" end
      ),

      # 4. Evaluation warnings
      ((($bh | keys) + ($ah | keys)) | unique[] | . as $h |
        ($bh[$h].warnings // []) as $bw | ($ah[$h].warnings // []) as $aw |
        ($aw[] | . as $w | if ($bw | index($w)) then "WARN_KEPT\t\($h)\t\($w)" else "WARN_NEW\t\($h)\t\($w)" end),
        ($bw[] | . as $w | if ($aw | index($w)) then empty else "WARN_GONE\t\($h)\t\($w)" end)
      )
    ] | sort[]
  '
}

case "${1:-}" in
  capture) shift; cmd_capture "$@" ;;
  diff)    shift; cmd_diff "$@" ;;
  *) die "usage: snapshot.sh <capture <file.json> | diff <before.json> <after.json>>" ;;
esac
