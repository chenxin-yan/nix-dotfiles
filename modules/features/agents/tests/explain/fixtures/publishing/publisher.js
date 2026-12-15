export function publish(article) {
  if (!article.approved) throw new Error("Not approved");
  article.public = true;
}
