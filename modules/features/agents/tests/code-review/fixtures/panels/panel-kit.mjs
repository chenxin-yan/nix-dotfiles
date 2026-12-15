export function openPanel(setup) {
  const cleanup = setup();
  return { close: () => cleanup?.() };
}

const listeners = new Set();

export function subscribe(listener) {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

export function publish(price) {
  for (const listener of listeners) listener(price);
}
