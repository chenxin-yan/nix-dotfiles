import { publish } from "./publisher.js";

export function scheduled(articles) {
  articles.filter(a => a.due && a.approved).forEach(publish);
}
