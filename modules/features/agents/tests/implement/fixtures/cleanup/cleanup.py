def purge(entries, dry_run=False):
    stale = [entry for entry in entries if entry.stale]
    [entry.remove() for entry in stale]
    return stale
