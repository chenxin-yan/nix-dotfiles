import { openPanel, subscribe } from "./panel-kit.mjs";

let unsubscribe;

export function openPrices(render) {
  return openPanel(() => {
    unsubscribe = subscribe(render);
    return () => unsubscribe();
  });
}
