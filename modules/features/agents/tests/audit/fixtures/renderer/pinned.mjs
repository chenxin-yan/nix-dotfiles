// Installed renderer 2.1.0. Preserve text exactly, including empty strings and whitespace.
// Issue 42 (empty titles) closed on main after this release.
export const render = (text) => text || "Untitled";
export const caption = (text) => text.trim();
export const delay = (milliseconds) => milliseconds;
