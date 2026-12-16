#!/usr/bin/env python3
"""Pull candidate statistics for a meta-analysis out of study PDFs, with page numbers.

Usage:
  python3 extract_stats.py paper1.pdf [paper2.pdf ...] --out extraction_candidates.csv [--tables tables_dir]

What it does
- Reads each page's text (pdfplumber) and finds reported statistics: t, F, chi-square, r, d/g,
  OR/RR/HR with 95% CI, b/beta with SE, M and SD, mean (SD) pairs, n/N, exact p, 95% CIs,
  plus words that flag SE versus SD, ITT versus TOT, and cluster randomization.
- Writes one row per candidate: file, page, type, the numbers parsed, and the surrounding text.
- Optionally saves every table it can detect as CSV (one file per table) for manual mapping.
- Lists pages with figures, which need a digitizer (WebPlotDigitizer) for values shown only in plots.

What it does NOT do
- Decide which number is the right effect for your question, or which group is treatment.
- Guarantee completeness: scanned pages, rotated tables and values only in figures are missed.
Every candidate is a lead. A human extractor confirms each value against the page before it enters
the effect-size sheet (record the page, table or figure in the sheet). It is not a coder and is never
counted in reliability statistics.
"""
import argparse, csv, os, re, sys

try:
    import pdfplumber
except ImportError:
    sys.exit("pdfplumber is needed: pip install --break-system-packages pdfplumber")

NUM = r"[-−–]?\s?\d*\.?\d+"
DASH = r"\s?(?:-|–|—|to|,)\s?"
PATTERNS = [
    ("t", rf"\bt\s?\(\s?(\d+\.?\d*)\s?\)\s?=\s?({NUM})"),
    ("F", rf"\bF\s?\(\s?(\d+)\s?,\s?(\d+\.?\d*)\s?\)\s?=\s?({NUM})"),
    ("chi2", rf"(?:χ\s?2|χ²|chi-?square[d]?)\s?\(\s?(\d+)(?:\s?,\s?N\s?=\s?(\d+))?\s?\)\s?=\s?({NUM})"),
    ("r", rf"\br\s?(?:\(\s?\d+\s?\))?\s?=\s?({NUM})"),
    ("d_or_g", rf"\b(?:Cohen'?s\s)?(?:d|g)\s?=\s?({NUM})"),
    ("effect_CI", rf"\b(OR|RR|HR|IRR|aOR|aRR|SMD|MD|WMD|ES|g|d)\s?[:=]?\s?({NUM})\s?[,;]?\s?[\(\[]?\s?(?:95\s?%\s?(?:CI|confidence interval)[:,]?\s?)[\(\[]?\s?({NUM}){DASH}({NUM})"),
    ("coef_SE", rf"\b(?:b|B|β|beta|coef(?:ficient)?)\s?=\s?({NUM})\s?,?\s?\(?\s?SE\s?=\s?({NUM})"),
    ("M_SD", rf"\bM\s?=\s?({NUM})\s?,\s?SD\s?=\s?({NUM})"),
    ("mean_paren", rf"\b({NUM})\s?\(\s?({NUM})\s?\)(?=\s?(?:vs\.?|versus|and|;|,))"),
    ("n", r"\b[Nn]\s?=\s?(\d[\d,]*)"),
    ("p_exact", rf"\bp\s?=\s?({NUM})"),
    ("CI95", rf"95\s?%\s?(?:CI|confidence interval)[:,]?\s?[\(\[]?\s?({NUM}){DASH}({NUM})"),
]
FLAGS = [
    ("flag_SE", r"\b(?:standard errors?|SEM|S\.E\.|\bSE\b)"),
    ("flag_SD", r"\b(?:standard deviations?|\bSD\b|S\.D\.)"),
    ("flag_ITT", r"intention[- ]to[- ]treat|\bITT\b"),
    ("flag_TOT", r"treatment[- ]on[- ]the[- ]treated|\bTOT\b|\bLATE\b|instrumental variable"),
    ("flag_cluster", r"cluster[- ]randomi[sz]ed|clustered (?:standard )?errors|randomi[sz]ed at the (?:village|school|market|group|firm) level"),
    ("flag_retraction", r"\bretract(?:ed|ion)\b|expression of concern|\bcorrigendum\b|\berratum\b"),
]


def clean(s):
    return s.replace("−", "-").replace("–", "-").replace(" ", "")


def scan(path, out_rows, tables_dir):
    base = os.path.basename(path)
    figure_pages = []
    with pdfplumber.open(path) as pdf:
        for pno, page in enumerate(pdf.pages, start=1):
            text = page.extract_text() or ""
            if page.images:
                figure_pages.append(pno)
            flat = re.sub(r"\s+", " ", text)
            for typ, pat in PATTERNS + FLAGS:
                for m in re.finditer(pat, flat, flags=re.IGNORECASE if typ.startswith("flag") else 0):
                    a, b = max(0, m.start() - 90), min(len(flat), m.end() + 90)
                    vals = "; ".join(clean(g) for g in m.groups() if g) if m.groups() else ""
                    out_rows.append({"file": base, "page": pno, "type": typ, "values": vals,
                                     "match": m.group(0)[:80], "context": flat[a:b],
                                     "verified_by": "", "use_in_sheet": "", "notes": ""})
            if tables_dir:
                for ti, tb in enumerate(page.extract_tables() or [], start=1):
                    if not tb or len(tb) < 2:
                        continue
                    os.makedirs(tables_dir, exist_ok=True)
                    fn = os.path.join(tables_dir, f"{os.path.splitext(base)[0]}_p{pno}_t{ti}.csv")
                    with open(fn, "w", newline="") as f:
                        csv.writer(f).writerows([[c if c is not None else "" for c in r] for r in tb])
    if not out_rows or all(r["file"] != base for r in out_rows):
        out_rows.append({"file": base, "page": "", "type": "no_text", "values": "",
                         "match": "", "context": "No statistics found: the PDF may be scanned (run OCR first) or report results only in figures.",
                         "verified_by": "", "use_in_sheet": "", "notes": ""})
    out_rows.append({"file": base, "page": ";".join(map(str, figure_pages)), "type": "figure_pages", "values": "",
                     "match": "", "context": "Pages with images: values shown only in plots need a digitizer, extracted twice.",
                     "verified_by": "", "use_in_sheet": "", "notes": ""})


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("pdfs", nargs="+")
    ap.add_argument("--out", default="extraction_candidates.csv")
    ap.add_argument("--tables", default=None, help="folder for detected tables as CSV")
    a = ap.parse_args()
    rows = []
    for p in a.pdfs:
        try:
            scan(p, rows, a.tables)
        except Exception as e:  # keep going with the other files
            rows.append({"file": os.path.basename(p), "page": "", "type": "error", "values": "",
                         "match": "", "context": str(e)[:200], "verified_by": "", "use_in_sheet": "", "notes": ""})
    with open(a.out, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader(); w.writerows(rows)
    from collections import Counter
    c = Counter((r["file"], r["type"]) for r in rows if r["type"] not in ("figure_pages",))
    for (fname, t), k in sorted(c.items()):
        print(f"{fname}\t{t}\t{k}")
    print(f"Wrote {len(rows)} rows to {a.out}. Every value must be checked against the page before use.")


if __name__ == "__main__":
    main()
