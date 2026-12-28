"""Inspect the exported PDF deliverables: page count, extracted text and a
rendered first page saved as PNG for visual review.

Run: python tool/inspect_pdf.py <pdf> <png-out>
"""
import sys

import fitz


def main() -> int:
    pdf_path, png_path = sys.argv[1], sys.argv[2]
    doc = fitz.open(pdf_path)
    print(f"file={pdf_path}")
    print(f"pages={doc.page_count}")
    text = "\n".join(page.get_text() for page in doc)
    print(f"chars={len(text)}")
    print("--- text ---")
    print(text)
    page = doc[0]
    pix = page.get_pixmap(dpi=150)
    pix.save(png_path)
    print(f"rendered={png_path} {pix.width}x{pix.height}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
