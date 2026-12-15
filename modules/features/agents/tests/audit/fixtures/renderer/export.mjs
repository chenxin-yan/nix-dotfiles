import { delay, render } from "./pinned.mjs";

// TODO: Restore the newline lost by the old renderer. Remove when render preserves it.
export const body = (text) => render(text).replace(/\n$/, "") + (text.endsWith("\n") ? "\n" : "");

// FIXME: Remove when render accepts empty titles (issue 42).
export const title = (text) => (text === "" ? "" : render(text));

// Temporary override: bypass the renderer's unwanted caption trimming.
export const label = (text) => text;

// TODO: Support fractional seconds by passing the exact millisecond value.
export const wait = (seconds) => delay(seconds * 1000);
