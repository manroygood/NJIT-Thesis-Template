# NJIT Thesis and Dissertation Template

> **Read the guide first: [NJIT-Thesis-Guide.pdf](https://github.com/manroygood/NJIT-Thesis-Template/releases/latest/download/NJIT-Thesis-Guide.pdf).** It explains every GSO rule and every feature of the template.
>
> **Print the two-page summary: [NJIT-Thesis-Quick-Reference.pdf](https://github.com/manroygood/NJIT-Thesis-Template/releases/latest/download/NJIT-Thesis-Quick-Reference.pdf).** It lists the first steps, the formatting habits to avoid, the common errors, and the checks to make before you submit.

A LaTeX template and user's guide for doctoral dissertations and master's theses at the New Jersey Institute of Technology (NJIT). It follows the formatting requirements of the NJIT Graduate Studies Office (GSO) as of December 2026: the GSO's 2025 Front Matter guide and the GSO's feedback on earlier versions of this template. The GSO's current guidelines and its reviewers have the final word; if they differ from the template, follow the GSO and please tell the maintainer (see [Contributing](#contributing)).

The template has two parts. The main folder holds a short **starter document** (two chapters, one appendix, a table, a figure, and a citation) in which you write your own thesis. The folder `guide/` holds the **guide**, a complete dissertation that is also the user's guide: it explains every feature of the template and every GSO rule, using the same class file and settings. The guide includes many of the features available in LaTeX, while the starter contains only a minimal set; copy any feature you need from the guide into your own files. A compiled copy of the guide, `NJIT-Thesis-Guide.pdf`, is attached to each release on the repository's [Releases page](https://github.com/manroygood/NJIT-Thesis-Template/releases), and [this link](https://github.com/manroygood/NJIT-Thesis-Template/releases/latest/download/NJIT-Thesis-Guide.pdf) always downloads the newest one.

---

## Start Here

1. Compile the starter document, `main.tex` in the main folder, without changing anything (see [How to Compile](#how-to-compile)).
2. In `biography.tex`, enter your title, name, degrees, and graduation date. In `approval.tex`, enter your advisor and committee.
3. Replace the placeholder text in `abstract.tex` and `acknowledgment.tex`.
4. Replace the text of `chapter1.tex`, `chapter2.tex`, and `appendix.tex` with your own, and add chapters as you need them. For anything more (a dedication, several appendices, a List of Symbols, theorems, algorithms), read the guide and copy what you need from `guide/`; Section 1.2 of the guide explains how.
5. Compile again after every few changes, so an error is easy to locate. Section 1.5 of the guide explains the most common errors.

Let the template do the formatting: never type the bibliography, spacing, indentation, or headings by hand (Section 1.4 of the guide). If the GSO says something the template produced is formatted incorrectly, email the maintainer (see [Contributing](#contributing)) so it can be fixed in the template for everyone.

For a master's thesis, use `\documentclass[12pt,thesis]{njit_thesis}` in `main.tex`.

## Requirements

- A LaTeX distribution from 2021 or later (TeX Live, MacTeX, or MiKTeX), because the template uses version 3 of `siunitx`. Overleaf works without any installation.
- For an accessible (tagged) PDF, which the GSO's accessibility checklist asks for, and to compile the guide: LaTeX from November 2025 or later (TeX Live 2025 or later; on Overleaf, set the TeX Live version to 2025 or later). Tested with TeX Live 2025 and 2026.
- A full installation includes every package the template needs. With a smaller one (BasicTeX, or `texlive-latex-base` on Linux), Appendix C.3 of the guide explains how to install missing packages.
- The `biber` program, for the bibliography. It is part of every full installation.

---

## Features

1. **GSO formatting, applied automatically**
   - 1.5-inch left margin; 1-inch top, bottom, and right margins.
   - Times font at 12 pt (`newtx`), for text and mathematics.
   - Body text double-spaced, including the abstract and acknowledgments, with 0.5-inch paragraph indents; headings, captions, tables, footnotes, lists, code, algorithms, and references single-spaced.
   - Front matter in the GSO's order: Abstract (unnumbered), Title Page (counts as i, unnumbered), Copyright Page (unnumbered; blank for a master's thesis), Approval Page (unnumbered), Biographical Sketch (first page number shown, iv), Dedication (optional), Acknowledgments, Table of Contents, List of Tables, List of Figures, List of Algorithms (optional), List of Symbols (optional), Glossary of Terms (optional).
   - Table of Contents starting at Chapter 1, with dot leaders and "(Continued)" headers on later pages.
   - References right after the last chapter, before all of the appendices, and an optional last appendix that lists supplementary files uploaded to ProQuest (`supplementary.tex`).
   - Five numbered heading levels, with one blank line above each level 2 heading and none above levels 3 to 5; untitled headings stop the build, and unnumbered ones are flagged.
   - Lines that run into the margin ("Overfull \hbox" in the log) are marked with a black bar in the PDF, so they cannot be missed; the class option `final` removes the bars.
   - A **Problem Report** page in front of the abstract lists every error and warning of the last compilation, with the page, file, and line, plus a hint for common ones. It also lists habits the guide asks students to avoid that the class finds in their own `.tex` files (`\noindent`, `\vspace`, `eqnarray`, old font commands such as `\bf`, `\def`, manual numbering, and citations and cross-references typed by hand), LaTeX commands such as `\i` or `\qed` redefined in the preamble, citation styles not in the template's table, and quotations opened with `"` and never closed. The page disappears when the problems are fixed; a line ending in `%NOCHECK` is not scanned, and the class option `final` hides the report. The problems are kept in `main.problems`.
   - Common mistakes are absorbed: a float placed with `[h]` alone gets `[htbp]`, and loading `algorithm2e` replaces the template's `algorithm` environment instead of clashing with it.
   - Captions with a bold label and no colon, table titles above and figure captions below, numbered by chapter. `\floatsource{...}` puts the source of a borrowed figure, table, or algorithm on a single-spaced 10 pt line below it, where it stays out of the lists. Floats are placed with `[htbp]` by default, and `\tablecontinued` gives a table that runs over several pages a bold "Table X.x (Continued)" title on each later page.

2. **Information entered once.** The title, name, degree, and date are set in `biography.tex` and printed on the abstract, title, copyright, approval, and biography pages, so the pages cannot disagree. The title and author are also written into the PDF's document properties.

3. **Presentations and publications from your bibliography.** Tag your own entries in `references.bib` with `keywords = {me}`, and they are listed in the Biographical Sketch, newest first.

4. **Appendices labeled the GSO's way.** One appendix (`\oneappendix{Title}` in `appendix.tex`) is labeled APPENDIX with no letter; several (`\chapter{Title}` in `appendixA.tex`, `appendixB.tex`, ...) are labeled APPENDIX A, APPENDIX B, and so on.

5. **Accessible PDFs.** Uncomment the `\DocumentMetadata` line at the top of `main.tex` and the PDF is tagged for screen readers, with its language and title set, alt text for figures, header rows in tables, and bookmarks for every part of the front matter. The guide is built this way and passes veraPDF's PDF/UA-2 check. Section 5.5 of the guide follows the GSO's PDF Accessibility Checklist step by step. A progressive JPEG, which a tagged PDF cannot include, is framed in red with a red caption and named in the log.

6. **A guide that teaches.** The guide demonstrates every heading level, theorem environments, numbered equations, figures and subfigures, `booktabs` and grid tables, a landscape table, a table that runs over several pages, code listings, numbered algorithms with a List of Algorithms, units with `siunitx`, footnotes, cross-references with `cleveref`, and a two-column List of Symbols and Glossary of Terms. It also covers exporting plots from MATLAB, Mathematica, and Python, permission to reuse figures, choosing a citation style, making the PDF accessible, and a checklist of the problems that most often cause the GSO to return a document.

---

## How to Compile

### `latexmk` (recommended)

```bash
latexmk -pdf main.tex
```

Run it in the main folder for your thesis, or run `latexmk -pdf NJIT-Thesis-Guide.tex` in `guide/` to build the guide, which finds the class file and settings in the folder above. `latexmk` runs `pdflatex` and `biber` as many times as needed for the citations, cross-references, and page numbers to settle.

### Manual compilation

```bash
pdflatex main.tex
biber main
pdflatex main.tex
pdflatex main.tex
```

### Overleaf

1. Download this repository as a ZIP file and upload it to Overleaf with **New Project**, then **Upload Project**. You may delete the `guide/` folder from the project; on Overleaf, read [the guide as a PDF](https://github.com/manroygood/NJIT-Thesis-Template/releases/latest/download/NJIT-Thesis-Guide.pdf) instead.
2. In the project's **Menu**, set the compiler to **pdfLaTeX** and the main document to `main.tex`.
3. Overleaf normally detects that the bibliography uses Biber. If the references show as "??", choose **Biber** in the bibliography setting.

### TeXShop, TeXstudio, and VS Code

Every `.tex` file starts with `% !TEX root = main.tex`, which tells TeXShop (and several other editors) to compile `main.tex` whichever file is open. Keep this line in every file, including new ones. The files in `guide/` name `NJIT-Thesis-Guide.tex` instead; change it to `main.tex` in any file you copy into the main folder. `main.tex` also has `% !TEX TS-program = pdflatexmk`, which makes TeXShop compile with `latexmk`. In other editors, choose pdfLaTeX and Biber, or `latexmk`.

---

## Project Structure

```
├── readme.md               # This file
├── .github/workflows/      # Builds the guide and quick reference PDFs on GitHub
├── LICENSE                 # LaTeX Project Public License notice
├── njit_thesis.cls         # Class file: the NJIT formatting rules
├── packages.tex            # Packages and citation style
├── macros.tex              # Your notation and theorem environments
├── njit-acm.bbx, .cbx      # ACM citation style (biblatex has none)
├── njit-aip.bbx, .cbx      # AIP citation style
├── njit-ama.bbx, .cbx      # AMA citation style
├── njit-asce.bbx, .cbx     # ASCE citation style (author-year)
├── njit-harvard.bbx, .cbx  # Harvard style, titles in sentence case
├── njit-trb.bbx, .cbx      # TRB citation style (author-year)
├── njit-vancouver.bbx, .cbx # Vancouver style, sentence case, commas between authors
├── main.tex                # Starter document; compile this one
├── references.bib          # Your bibliography database
├── abstract.tex            # Abstract text
├── approval.tex            # Advisor and committee
├── biography.tex           # Title, name, degrees, and graduation date
├── acknowledgment.tex      # Acknowledgments
├── chapter1.tex            # Chapter 1 (with a table and a citation)
├── chapter2.tex            # Chapter 2 (with a figure)
├── appendix.tex            # A single appendix
├── Graphics/               # Images for your figures
└── guide/                  # The guide: a full dissertation that explains the template
    ├── NJIT-Thesis-Guide.tex  # Its master file; compiles to NJIT-Thesis-Guide.pdf
    ├── NJIT-Thesis-Quick-Reference.tex # Two-page summary of the guide; compile after the guide
    ├── list-start-here.tex, list-hands-off.tex, list-errors.tex, list-submit.tex
    │                       # Lists shared by the guide and the quick reference
    ├── references.bib      # Sample bibliography, one entry of each common type
    ├── abstract.tex, approval.tex, biography.tex, dedication.tex, acknowledgment.tex
    ├── listofsymbols.tex   # List of Symbols
    ├── listofdefinitions.tex # Glossary of Terms
    ├── chapter1.tex        # Chapter 1: getting started
    ├── chapter2.tex        # Chapter 2: what the GSO requires
    ├── table.tex           # Sample table, \input by chapter2.tex
    ├── chapter3.tex        # Chapter 3: writing the text
    ├── chapter4.tex        # Chapter 4: figures and tables
    ├── chapter5.tex        # Chapter 5: references and submission
    ├── appendixA.tex       # Appendix A: how appendices work (several appendices)
    ├── appendixB.tex       # Appendix B: citation styles
    ├── appendixC.tex       # Appendix C: the packages and their options
    ├── appendixD.tex       # Appendix D: the template's files
    ├── appendix.tex        # Alternative: a single appendix (see guide/NJIT-Thesis-Guide.tex)
    ├── supplementary.tex   # Last appendix: list of supplementary files
    ├── appendix-rules.tex  # Shared text, \input by appendix.tex and appendixA.tex
    ├── appendix-demo.tex   # Shared equations, figures, and table, \input by the same two
    ├── Graphics/           # Images for the guide's figures
    └── citation-styles/    # Pages of Appendix B: every citation style on the same sources
```

---

## Template Version

The date in the `\def\njit@version` line near the top of `njit_thesis.cls` is the template's version; the class also prints it in the log. The class writes it into each PDF's document properties, so anyone can see which version of the template a thesis was made with, without knowing LaTeX: in Adobe Acrobat Reader choose **File > Properties** and look at **Application**; in macOS Preview choose **Tools > Show Inspector** and look at **Content creator**; on the command line, run `pdfinfo main.pdf` and look at **Creator**. It reads, for example, "LaTeX with the NJIT thesis template, version 2026/12/16". Maintainers: change the date in `\def\njit@version` whenever you release a new version. Publishing a release on GitHub runs the workflow in `.github/workflows/build-pdfs.yml`, which builds `guide/NJIT-Thesis-Guide.pdf` and then `guide/NJIT-Thesis-Quick-Reference.pdf` (the quick reference reads the guide's section numbers, so the guide comes first) and attaches both to the release. Every push to `main` builds them too, as a downloadable artifact of the workflow run.

---

## History

Students and faculty of the NJIT Department of Mathematical Sciences have built and revised this template:

- **2001:** Adrienne C. N. James (first edition), Jerry Jen-Sou Chen, Eliana Antoniou
- **2002–2003:** Stephen A. Kunec, Hoa Kien Tran
- **2014:** Shoubhik Mondal
- **2022:** Prof. Roy Goodman, Dr. Jimmie Adriazola, Prof. Christina Frederick
- **2026:** Prof. Roy Goodman, with help from Claude: a rewritten class file that follows the GSO's current rules, support for master's theses, and a sample document rewritten as a guide for students in every program. Ester Flaim of the Graduate Studies Office contributed to and edited this revision

## Contributing

Maintainer: Prof. Roy Goodman (goodman@njit.edu). If you find a mistake, learn that the GSO has changed a rule, or work out how to handle something the template does not cover, please send a pull request to [github.com/manroygood/NJIT-Thesis-Template](https://github.com/manroygood/NJIT-Thesis-Template) or email a suggestion. Contributors are credited in the history above and at the top of `njit_thesis.cls`.

## License

The class file `njit_thesis.cls` is distributed under the [LaTeX Project Public License](https://www.latex-project.org/lppl/), version 1.3c or later; see `LICENSE`. The starter document and the guide files are meant to be copied and changed: you may use them, with or without changes, for your own thesis or dissertation without restriction.
