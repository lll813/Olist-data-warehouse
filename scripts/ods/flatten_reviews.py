import csv
import os
from pathlib import Path

RAW_DIR = Path(os.environ.get("OLIST_RAW_DIR", "raw"))
SRC = RAW_DIR / "olist_order_reviews_dataset.csv"
DST = RAW_DIR / "olist_order_reviews_flat.csv"


def main():
    if not SRC.exists():
        raise SystemExit("找不到源文件: %s" % SRC)

    with open(SRC, "r", encoding="utf-8", newline="") as fin, \
            open(DST, "w", encoding="utf-8", newline="") as fout:
        reader = csv.reader(fin)
        writer = csv.writer(fout, quoting=csv.QUOTE_MINIMAL)

        header = next(reader)
        writer.writerow([h.lstrip("\ufeff") for h in header])

        n = 0
        for row in reader:
            row = [c.replace("\r", " ").replace("\n", " ").strip() for c in row]
            writer.writerow(row)
            n += 1

    print("写出 %s 行 -> %s" % (format(n, ","), DST))


if __name__ == "__main__":
    main()
