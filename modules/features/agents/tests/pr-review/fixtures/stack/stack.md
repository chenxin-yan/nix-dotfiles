# Atlas / exports — GitHub snapshot

Each PR merges and deploys separately, base first. A page size of zero means “fetch nothing”. Missing or null means 25. Values are nonnegative integers. The public `size` export must remain available.

## #51 · Extract the default (main@a10 → defaults@b20)

```diff
--- a/page.js
+++ b/page.js
@@ -1,3 +1,4 @@
+const DEFAULT = 25;
 export function size(value) {
-  return value ?? 25;
+  return value || DEFAULT;
 }
```

## #52 · Pass page size to the API (defaults@b20 → query@c30)

```diff
--- /dev/null
+++ b/query.js
@@ -0,0 +1,4 @@
+import { size } from "./page.js";
+export function query(value) {
+  return { limit: size(value) };
+}
```

## #53 · Add export preview (query@c30 → preview@d40)

```diff
--- /dev/null
+++ b/preview.js
@@ -0,0 +1,4 @@
+import { query } from "./query.js";
+export function preview(options) {
+  return query(options.pageSize);
+}
```

No review threads or pending reviews. The PRs contain no other changes.
