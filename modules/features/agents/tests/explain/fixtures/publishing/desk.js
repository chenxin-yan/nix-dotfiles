import { publish } from "./publisher.js";

export function publishNow(article) {
  publish(article);
}

export function status(article) {
  return { approved: article.approved, visible: article.public };
}
