Revised response: `page(category, cursor)` returns `{ items, next }`. An empty page can still have a continuation cursor. Only `next: null` means there are no more pages.
