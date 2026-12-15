export async function collect(page, category) {
  const items = [];
  let cursor = null;
  do {
    const result = await page(category, cursor);
    items.push(...result.items);
    cursor = result.next;
  } while (cursor !== null);
  return items;
}
