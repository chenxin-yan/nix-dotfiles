def csv_text(rows):
    if not rows:
        return ""
    return "id,total\n" + "".join(f"{key},{total}\n" for key, total in rows)
