export function lookup(table, key) {
  // Retrieve the value or null when it is missing.
  return table.get(key) ?? null;
}
