import { performance } from "node:perf_hooks";

function compile(pattern) {
  const re = new RegExp(pattern);
  return row => re.test(row);
}

const cache = new Map();
function validate(pattern, row) {
  if (!cache.has(pattern)) cache.set(pattern, compile(pattern));
  return cache.get(pattern)(row);
}

const pattern = "^[0-9]+$";
const rows = Array.from({ length: 100000 }, (_, i) => i % 5 ? String(i) : "invalid");
for (const [name, check] of [
  ["Pine", row => compile(pattern)(row)],
  ["Elm", row => validate(pattern, row)],
]) {
  const start = performance.now();
  const accepted = rows.filter(check).length;
  console.log(name, accepted, "accepted in", performance.now() - start, "ms");
}
