VERSION = "1.4.0"


def select_articles(articles, settings):
    if settings.get("include_drafts", True):
        return articles
    return [article for article in articles if not article["draft"]]
