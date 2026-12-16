%%%% DOCUMENT HISTORY %%%%%
% Over the years, many NJIT DMS PhD students and faculty have contributed to this document:
% 2001: Adrienne C. N. James, First Edition
% 2001: Jerry Jen-Sou Chen, Contributor, First Edition
% 2001: Eliana Antoniou, revisions
% 2002: Stephen A. Kunec, revisions
% 2003: Hoa Kien Tran, revisions
% 2014: Shoubhik Mondal, revisions
% 2022: Jimmie Adriazola, Prof. Roy Goodman, & Prof. Christina Frederick, revisions
% 2026: Prof. Roy Goodman, with help from Claude: rewrite for the GSO's
%       current rules, master's theses, and a guide that teaches;
%       Ester Flaim (Graduate Studies Office) contributed and edited
%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
% This file may be distributed and/or modified under the conditions of the
% LaTeX Project Public License, either version 1.3c of this license or (at
% your option) any later version: https://www.latex-project.org/lppl.txt
% Current Maintainer: Roy Goodman (goodman@njit.edu). See LICENSE.
%
% CONTENTS OF THIS FILE
%    1. Class options and base class
%    2. Packages
%    3. Page layout, spacing, and page numbers
%    4. Lists and bibliography spacing
%    5. Chapter and section headings
%    6. Table of Contents, List of Figures, and List of Tables
%    7. Front matter: data commands
%    8. Front matter: page generators
%    9. List of Symbols and Glossary of Terms
%   10. Main body and appendices
%   11. Footnotes and utility macros
%   12. Compatibility with older versions of this class
%   13. Problem report
%
% Internal macros start with \njit@ so they cannot clash with packages.

\NeedsTeXFormat{LaTeX2e}
% Template version: the date of the last change to the template, as
% YYYY/MM/DD. Change it whenever a new version is released. It is printed in
% the log and stored in the PDF's document properties (see \njit@pdfinfo),
% so the GSO can tell which version of the template a student used.
\def\njit@version{2026/12/13}
\ProvidesClass{njit_thesis}[\njit@version\space NJIT Dissertation LaTeX class]

% =============================================================
% 1. Class options and base class
% =============================================================
% Document type: "dissertation" (Ph.D., default) or "thesis" (master's)
\newif\ifnjit@thesis
\DeclareOption{thesis}{\njit@thesistrue}
\DeclareOption{dissertation}{\njit@thesisfalse}
% Overfull lines: every line that runs into the right margin ("Overfull
% \hbox" in the log) gets a black bar beside it in the PDF, so a student sees
% it without reading the log; the GSO returns pages with text in the margin.
% Fixing the line removes the bar. The option "final" removes all bars (it is
% also report's option of that name), but it does not fix the lines.
\newif\ifnjit@final
\DeclareOption{final}{\njit@finaltrue\PassOptionsToClass{final}{report}}

% Pass any other options to the underlying report class
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{report}}
\ProcessOptions\relax

% Base report class with 12pt default
\LoadClass[12pt]{report}

% Mark overfull lines with a black bar in the margin (see "final" above)
\ifnjit@final\else\setlength{\overfullrule}{5pt}\fi

% Number headings down to level 5 (X.x.x.x.x); the TOC lists chapters,
% sections (X.x) and subsections (X.x.x) only (GSO heading levels)
\setcounter{secnumdepth}{5}
\setcounter{tocdepth}{2}

% =============================================================
% 2. Packages
% =============================================================
% Standard NJIT Thesis Margins:
% 1.5 in left margin (for binding), 1.0 in right, top, and bottom margins
\RequirePackage[
  letterpaper,
  top=1.0in,
  bottom=1.0in,
  left=1.5in,
  right=1.0in,
  headheight=15pt,
  headsep=0.3in,
  footskip=0.5in
]{geometry}
\RequirePackage{setspace}   % double and single spacing
\RequirePackage{pdflscape}  % landscape pages, rotated in the PDF viewer
\RequirePackage{etoolbox}   % \AtEndPreamble, \ifblank, \AtBeginEnvironment
\RequirePackage{xcolor}     % red titles of unnumbered headings
\RequirePackage{caption}    % caption layout
\RequirePackage{array}      % column types of the symbol and glossary tables
\RequirePackage{longtable}  % symbol and glossary tables that break across pages

% PDF tagging (accessibility). When the first line of main.tex is
% \DocumentMetadata{... tagging=on}, LaTeX tags the PDF: it records which
% text is a heading, a paragraph, a list, a table, or a figure, so that
% screen readers can read the thesis. LaTeX tags its own commands; these
% helpers tag the parts that this class typesets itself. Without tagging,
% or with a LaTeX older than 2025-11, they do nothing.
\ExplSyntaxOn
% \njit@starttitle{Title} ... \njit@stoptitle: the class's own chapter-level
% headings (front matter, lists) start a new section of the PDF's
% structure, titled Title, with the text in between as its heading (H1)
\cs_new_protected:Npn \njit@starttitle #1
  {
    \str_if_exist:cT { l__socket_tagsupport/sec/begin_plug_str }
      {
        \protected@edef \l_tmpa_tl {#1}
        \UseTaggingSocket{sec/end}{0}
        \UseTaggingSocket{sec/begin}{{0}{tag=\UseStructureName{sec/0}}}
        \use:e
          {
            \exp_not:N \UseTaggingSocket{sec/title/begin}
              {{0}{\exp_not:V \l_tmpa_tl}}
          }
      }
  }
\cs_new_protected:Npn \njit@stoptitle
  {
    \str_if_exist:cT { l__socket_tagsupport/sec/title/end_plug_str }
      { \UseTaggingSocket{sec/title/end} }
  }
% \njit@artifact{...}: decoration (column headers of the lists) that a
% screen reader should skip
\cs_new_protected:Npn \njit@artifact #1
  {
    \bool_lazy_and:nnTF
      { \cs_if_exist_p:N \tag_if_active_p: } { \tag_if_active_p: }
      { \tag_mc_begin:n { artifact } #1 \tag_mc_end: }
      { #1 }
  }
% A paragraph that is all decoration, such as a signature line
\cs_new_protected:Npn \njit@artifactpar #1
  {
    \bool_lazy_and:nnTF
      { \cs_if_exist_p:N \tag_if_active_p: } { \tag_if_active_p: }
      {
        \group_begin:
          \tagpdfparaOff
          \tag_mc_begin:n { artifact } #1 \par \tag_mc_end:
        \group_end:
      }
      { #1 \par }
  }
% A rule drawn for layout (a table rule, the footnote rule): an artifact,
% even inside other content
\cs_new_protected:Npn \njit@artrule #1
  {
    \bool_lazy_and:nnTF
      { \cs_if_exist_p:N \tag_if_active_p: } { \tag_if_active_p: }
      { \tag_mc_artifact_group_begin:n { layout } #1 \tag_mc_artifact_group_end: }
      { #1 }
  }
% Text in a tabbing environment, which LaTeX's tagging does not mark as
% content of its own (used in the Biographical Sketch)
\cs_new_protected:Npn \njit@tabtext #1
  {
    \bool_lazy_and:nnTF
      { \cs_if_exist_p:N \tag_if_active_p: } { \tag_if_active_p: }
      { \tag_mc_begin:n { } #1 \tag_mc_end: }
      { #1 }
  }
% Typeset a box with tagging stopped (it is marked as an artifact where
% it is used)
\cs_new_protected:Npn \njit@tagstop { \cs_if_exist_use:N \tag_stop: }
\cs_new_protected:Npn \njit@tagstart { \cs_if_exist_use:N \tag_start: }
\ExplSyntaxOff

% =============================================================
% 3. Page layout, spacing, and page numbers
% =============================================================
\doublespacing

% Paragraph indent: 0.5 in (GSO)
\setlength{\parindent}{0.5in}

% Captions: bold label ("Figure 2.1") followed by two spaces, no colon (GSO)
\DeclareCaptionLabelSeparator{njit}{\ \ }
\captionsetup{
  font={singlespacing,normalsize},
  labelfont=bf,
  labelsep=njit,
  justification=justified,
  singlelinecheck=false
}
\captionsetup[table]{position=above, skip=6pt}
\captionsetup[figure]{position=below, skip=6pt}
% With tagging on, LaTeX replaces the caption package's layout with its
% own (centered, "Figure 1.1:") at the start of the document. Put the
% layout above back, with LaTeX's tags: Caption for the caption, Lbl for
% its label ("Figure 1.1"), P for its text.
\ExplSyntaxOn
\AddToHook{begindocument/end}
  {
    \cs_if_exist:NT \@current@float@struct
      {
        \long\def\@makecaption#1#2
          {
            \tl_set:Ne \l_tmpa_tl % floats of the float package have no structure
              {
                \int_compare:nNnF { 0 \@current@float@struct } = { 0 }
                  { \@current@float@struct }
              }
            \UseTaggingSocket{caption/begin}{\l_tmpa_tl}
            \caption@make@above
            \group_begin:
              \caption@applyfont
              \ifcaption@star \else
                \UseTaggingSocket{caption/label/begin}
                { \captionlabelfont #1 }
                \UseTaggingSocket{caption/label/end}
                \nobreak \ \ %
              \fi
              \UseTaggingSocket{para/begin}
              #2 \par
            \group_end:
            \caption@make@below
            \UseTaggingSocket{caption/end}
          }
      }
  }
\ExplSyntaxOff

% Source of a figure, table, or algorithm that you did not create:
% \floatsource{...} after the \caption of a figure, after the tabular of a
% table, or after the algorithmic environment of an algorithm. It prints
% "Source: ..." in 10 pt, single-spaced, with no extra space above it, and
% it is not copied into the List of Figures, Tables, or Algorithms (GSO).
\newcommand{\floatsource}[1]{%
  \par
  {\footnotesize\setstretch{1}\raggedright\parindent\z@ Source: #1\par}}

% Progressive JPEGs. A JPEG saved as "progressive" cannot go into a PDF 2.0
% file, the version that an accessible (tagged) PDF uses, and some PDF
% checkers reject it. pdfLaTeX reads the start of every JPEG that
% \includegraphics loads. For a progressive one it writes a warning naming
% the file, draws a thick red frame over the edges of the image, and prints
% the figure's caption in red. In a PDF 2.0 file, where pdfLaTeX cannot
% include the image at all, a red frame of the same size, marked
% "PROGRESSIVE JPEG", takes its place so the document still compiles.
% The fix: open the image in any image editor and save it again as a
% standard (baseline) JPEG, or as a PNG.
\newif\ifnjit@badjpeg   % a progressive JPEG in the current figure
\newif\ifnjit@progjpeg  % the JPEG just read is progressive
\AddToHook{env/figure/begin}{\global\njit@badjpegfalse}
\DeclareCaptionFont{njitjpeg}{\ifnjit@badjpeg\color{red}\fi}
\captionsetup{font+={njitjpeg}}
% \njit@jpegscan{file}: walk the JPEG markers to the first frame header
% (SOFn). SOF2, SOF6, SOF10, and SOF14 are progressive. Also record the
% size in pixels, \njit@jpegw x \njit@jpegh.
\def\njit@jpegscan#1{%
  \global\njit@progjpegfalse
  \ifnum\pdfstrcmp{\pdffiledump offset 0 length 2 {#1}}{FFD8}=\z@
    \@tempcnta=2 \@tempcntb=0
    \loop
      \edef\njit@tmp{\pdffiledump offset \@tempcnta\space length 4 {#1}}%
      \expandafter\njit@jpegseg\njit@tmp\relax\relax\relax\relax\relax\relax\relax\relax\njit@end{#1}%
      \advance\@tempcntb\@ne
      \ifnum\@tempcntb<200 \repeat
  \fi}
\def\njit@jpegseg#1#2#3#4#5#6#7#8#9\njit@end{\njit@jpegseg@{#1#2}{#3#4}{#5#6#7#8}}
\def\njit@jpegseg@#1#2#3#4{% #1 = FF, #2 = marker, #3 = segment length, #4 = file
  \ifnum\pdfstrcmp{#1}{FF}=\z@
    \njit@jpegsof{#2}%
    \ifnum\njit@sof>\z@
      \ifnum\njit@sof=\tw@ \global\njit@progjpegtrue \fi
      \edef\njit@tmp{\pdffiledump offset \numexpr\@tempcnta+5\relax\space length 4 {#4}}%
      \expandafter\njit@jpegsize\njit@tmp\njit@end
      \@tempcntb=200
    \else
      \advance\@tempcnta \numexpr 2+"#3\relax
    \fi
  \else
    \@tempcntb=200
  \fi}
\def\njit@jpegsize#1#2#3#4#5#6#7#8\njit@end{%
  \edef\njit@jpegh{\number"#1#2#3#4}\edef\njit@jpegw{\number"#5#6#7#8}}
% \njit@sof = 0 (not a frame header), 1 (other frame), 2 (progressive)
\def\njit@jpegsof#1{%
  \chardef\njit@sof=\z@
  \ifnum"#1>"BF \ifnum"#1<"D0
    \chardef\njit@sof=\@ne
    \ifnum"#1="C4 \chardef\njit@sof=\z@ \fi % not frame headers
    \ifnum"#1="C8 \chardef\njit@sof=\z@ \fi
    \ifnum"#1="CC \chardef\njit@sof=\z@ \fi
    \ifnum"#1="C2 \chardef\njit@sof=\tw@ \fi % progressive
    \ifnum"#1="C6 \chardef\njit@sof=\tw@ \fi
    \ifnum"#1="CA \chardef\njit@sof=\tw@ \fi
    \ifnum"#1="CE \chardef\njit@sof=\tw@ \fi
  \fi\fi}
% Draw a 3 pt red frame over the edges of a box without changing its size
\newbox\njit@framebox
\def\njit@redframe#1#2{% #1 = box contents, #2 = label in the middle
  \setbox\njit@framebox\hbox{#1}%
  \hbox{%
    \rlap{\copy\njit@framebox}%
    {\color{red}%
      \rlap{\vrule width\wd\njit@framebox height\ht\njit@framebox
                   depth-\dimexpr\ht\njit@framebox-3pt\relax}%
      \rlap{\vrule width\wd\njit@framebox height3pt}%
      \rlap{\vrule width3pt height\ht\njit@framebox}%
      \rlap{\hbox to\wd\njit@framebox{\hfil\vrule width3pt height\ht\njit@framebox}}%
      \hbox to\wd\njit@framebox{\hss
        \raise.5\ht\njit@framebox\hbox{\normalsize\bfseries #2}\hss}}}}
\AtBeginDocument{%
  \ifdefined\pdffiledump\ifdefined\Gread@jpg
    \let\njit@Gread@jpg\Gread@jpg
    \let\njit@Ginclude@jpg\Ginclude@jpg
    \def\Gread@jpg#1{%
      \njit@jpegscan{#1}%
      \ifnjit@progjpeg
        \global\njit@badjpegtrue
        \ClassWarning{njit_thesis}{`#1' is a progressive JPEG.\MessageBreak
          It is framed in red and its caption is red.\MessageBreak
          \ifnum\pdfmajorversion>\@ne
            A PDF 2.0 file cannot include it, so a red\MessageBreak
            box takes its place.\MessageBreak
          \fi
          Open it in an image editor and save it as a\MessageBreak
          standard (baseline) JPEG or as a PNG}%
        \ifnum\pdfmajorversion>\@ne
          \let\Gin@attr@hash\@empty
          \def\Gin@llx{0}\let\Gin@lly\Gin@llx
          \let\Gin@urx\njit@jpegw \let\Gin@ury\njit@jpegh
          \expandafter\edef\csname #1 image\endcsname{%
            \hbox to \njit@jpegw bp{\vrule width\z@ height\njit@jpegh bp\hfil}}%
        \else
          \njit@Gread@jpg{#1}%
        \fi
      \else
        \njit@Gread@jpg{#1}%
      \fi}%
    \def\Ginclude@jpg#1{%
      \ifnjit@progjpeg
        \global\njit@progjpegfalse
        \njit@redframe{\njit@Ginclude@jpg{#1}}%
          {\ifnum\pdfmajorversion>\@ne PROGRESSIVE JPEG\fi}%
      \else
        \njit@Ginclude@jpg{#1}%
      \fi}%
  \fi\fi}

% Every figure, table, and algorithm is placed with [htbp] unless you give
% another placement: here, at the top or bottom of a page, or on a page of
% floats.
\def\fps@figure{htbp}
\def\fps@table{htbp}

% A table too long for one page (longtable environment): put
% \tablecontinued in the \endhead part, so every page after the first
% starts with "Table X.x (Continued)" in bold. It is not listed in the
% List of Tables (GSO).
\newcommand{\tablecontinued}{%
  \caption*{\textbf{\tablename~\thetable\ (Continued)}}}

% No widow or orphan lines. Hyphenation uses the LaTeX defaults;
% \emergencystretch lets TeX loosen a line slightly instead of letting
% it run into the margin.
\widowpenalty=10000
\clubpenalty=10000
\setlength{\emergencystretch}{1.5em}

% A page holding only floats starts them at the top of the page instead of
% centering them vertically (GSO).
\setlength\@fptop{0\p@}
\setlength\@fpsep{20\p@ \@plus 4\p@}
\setlength\@fpbot{0\p@ \@plus 1fil}
% Let a large figure or table share a page with text, at the top or bottom,
% instead of getting a page to itself that interrupts the text around it.
\renewcommand{\topfraction}{0.85}
\renewcommand{\bottomfraction}{0.7}
\renewcommand{\textfraction}{0.1}
\renewcommand{\floatpagefraction}{0.8}

% Display math after a blank line. A blank line before \[, equation, align,
% or another display environment ends the paragraph, and TeX then sets an
% empty line of text above the display. Mid-page that empty line adds a gap;
% at the top of a page it stays there (only glue is discarded at a page
% break), so the display starts lower than the text on other pages.
% Starting the display with \noindent lets TeX drop the empty line, so the
% display is spaced as if there were no blank line before it; the blank
% line still allows a page break there.
% A display typed with $$ ... $$ (plain TeX, not supported by LaTeX) gets
% none of this and is spaced wrongly, so the class writes a warning for it.
% \njit@inenvdisplay is true only inside the environments listed below; a
% display that starts anywhere else came from $$ (or from a package that
% uses $$ itself).
\newif\ifnjit@inenvdisplay
\def\njit@displayafterblank{\ifvmode\noindent\fi}
\def\njit@displayenv#1{%
  \AddToHook{env/#1/before}{\njit@displayafterblank}%
  \AddToHook{env/#1/begin}{\njit@inenvdisplaytrue}}
\everydisplay\expandafter{\the\everydisplay
  \ifnjit@inenvdisplay\else
    \ClassWarning{njit_thesis}{Display math typed with $$ ... $$.\MessageBreak
      Use \protect\[ ... \protect\] or an equation environment\MessageBreak
      instead; $$ is not supported by LaTeX and is\MessageBreak
      spaced incorrectly}%
  \fi}
\njit@displayenv{equation}  \njit@displayenv{equation*}
\njit@displayenv{align}     \njit@displayenv{align*}
\njit@displayenv{alignat}   \njit@displayenv{alignat*}
\njit@displayenv{flalign}   \njit@displayenv{flalign*}
\njit@displayenv{gather}    \njit@displayenv{gather*}
\njit@displayenv{multline}  \njit@displayenv{multline*}
\njit@displayenv{displaymath}
\njit@displayenv{eqnarray}  \njit@displayenv{eqnarray*}

% NJIT plain pagestyle: page numbers centered in footer in bold
\def\ps@plain{%
  \let\@oddhead\@empty
  \let\@evenhead\@empty
  \def\@oddfoot{\normalfont\hfil{\bfseries\thepage}\hfil}%
  \def\@evenfoot{\normalfont\hfil{\bfseries\thepage}\hfil}%
}
\pagestyle{plain}

% =============================================================
% 4. Lists and bibliography spacing
% =============================================================
% Lists and references: single-spaced within an entry, one blank
% (single-spaced) line between entries (GSO). The same gap separates
% entries in the TOC and lists and rows of the symbol and glossary tables.
\newlength{\njit@entrysep}
% One single-spaced line at 12pt (14.5pt)
{\normalsize\singlespacing\global\njit@entrysep\baselineskip}
\def\njit@listspacing{%
  \itemsep\njit@entrysep \parsep\z@ \partopsep\z@}
\def\njit@listi{\leftmargin\leftmargini \njit@listspacing \topsep\njit@entrysep}
\def\njit@listii{\leftmargin\leftmarginii
  \labelwidth\leftmarginii \advance\labelwidth-\labelsep
  \njit@listspacing \topsep\z@}
\def\njit@listiii{\leftmargin\leftmarginiii
  \labelwidth\leftmarginiii \advance\labelwidth-\labelsep
  \njit@listspacing \topsep\z@}
\def\njit@liststyle{%
  \par % end the lead-in paragraph first, so it keeps double spacing
  \singlespacing
  \let\@listi\njit@listi \let\@listI\njit@listi
  \let\@listii\njit@listii \let\@listiii\njit@listiii}
\AtBeginEnvironment{itemize}{\njit@liststyle}
\AtBeginEnvironment{enumerate}{\njit@liststyle}
% Verbatim text is single-spaced, and the lines just above and below it are
% one double-spaced line away, as if it were a line of the paragraph, with
% no extra paragraph space (GSO).
\AtBeginEnvironment{verbatim}{%
  \par\topsep\dimexpr\baselineskip-\njit@entrysep\relax\partopsep\z@
  \setstretch{1}}
% Below it, the next line already has double-spaced leading of its own.
\AtEndEnvironment{verbatim}{\@topsepadd\z@}
% Source code and pseudocode are single-spaced (GSO). \par first, so the
% paragraph before keeps double spacing.
\AtBeginEnvironment{lstlisting}{\par\setstretch{1}}
\AtBeginEnvironment{algorithmic}{\par\setstretch{1}}
\AtBeginEnvironment{longtable}{\setstretch{1}}

\AtEndPreamble{%
  \@ifpackageloaded{biblatex}{%
    \AtBeginBibliography{\singlespacing\emergencystretch=2em\relax}%
    \setlength{\bibitemsep}{\njit@entrysep}%
    \setlength{\bibparsep}{\z@}%
    % Unnumbered list for the Biographical Sketch publications
    \defbibenvironment{njitpubs}
      {\list{}{\setlength{\leftmargin}{\bibhang}%
               \setlength{\itemindent}{-\leftmargin}%
               \setlength{\itemsep}{\bibitemsep}%
               \setlength{\parsep}{\bibparsep}}}
      {\endlist}
      {\item}%
  }{}%
}

% =============================================================
% 5. Chapter and section headings
% =============================================================
\renewcommand{\contentsname}{TABLE OF CONTENTS}
\renewcommand{\listfigurename}{LIST OF FIGURES}
\renewcommand{\listtablename}{LIST OF TABLES}
\renewcommand{\chaptername}{CHAPTER}
\renewcommand{\appendixname}{APPENDIX}
\renewcommand{\bibname}{REFERENCES}
\renewcommand{\indexname}{INDEX}

% Every heading must have a title (GSO). An empty or blank title stops the
% build with an error that names the offending heading.
\newcommand{\njit@checktitle}[2]{%
  \ifblank{#2}{%
    \ClassError{njit_thesis}%
      {Untitled \@backslashchar#1 on input line \the\inputlineno}%
      {NJIT does not allow untitled chapters, sections, or subsections.^^J%
       Give this \@backslashchar#1 a title. Press Enter to continue anyway.}%
  }{}%
}

% PDF bookmarks (the outline pane of a PDF viewer; WCAG 2.4.5). hyperref's
% bookmarksnumbered option puts the chapter number or appendix letter in
% front of each title ("1 Getting Started", "Appendix B Citation Styles").
% Chapter titles go into the Table of Contents in uppercase, as NJIT
% requires, but into the bookmarks as typed. \njit@bookmark adds a
% bookmark for a front-matter page, which has no TOC entry.
\PassOptionsToPackage{bookmarksnumbered}{hyperref}
% The PDF states its language, English, so that screen readers pronounce it
% correctly, and asks PDF viewers to show the title, not the file name, in
% the window bar (WCAG 3.1.1 and 2.4.2). hyperref takes these two options
% only before \begin{document}, so they are passed to it here.
\PassOptionsToPackage{pdflang=en-US,pdfdisplaydoctitle=true}{hyperref}
\newcommand{\njit@tocupper}[1]{\protect\texorpdfstring{\protect\MakeUppercase{#1}}{#1}}
\AtBeginDocument{\providecommand\texorpdfstring[2]{#1}}
\newcommand{\njit@bmappendix}{\protect\texorpdfstring{\appendixname}{Appendix}}
\newcount\njit@bmcount
\newcommand{\njit@bookmark}[1]{%
  \ifdefined\pdfbookmark
    \global\advance\njit@bmcount\@ne
    \pdfbookmark[0]{#1}{njit.front.\the\njit@bmcount}%
  \fi}

% Chapters start a new page with the plain pagestyle (centered page number)
\def\chapter{\clearpage \thispagestyle{plain} \global\@topnum\z@
  \@afterindentfalse \@ifstar\@schapter{\@dblarg\@chapter}}
% (This is \secdef\@chapter\@schapter written out: with tagging on, LaTeX
% 2026-06 and later replaces a \chapter that uses \secdef with its own
% layout.)

% Numbered chapters, and lettered appendices after \appendix
\def\@chapter[#1]#2{%
  \njit@checktitle{chapter}{#2}%
  \ifnum \c@secnumdepth >\m@ne
    \refstepcounter{chapter}%
    \typeout{\@chapapp\space\thechapter.}%
    \ifnjit@appendix
      \addcontentsline{toc}{appendix}{\protect\numberline{\njit@bmappendix~\thechapter}\njit@tocupper{#1}}%
    \else
      \addcontentsline{toc}{chapter}{\protect\numberline{\thechapter}\njit@tocupper{#1}}%
    \fi
  \else
    \addcontentsline{toc}{chapter}{\njit@tocupper{#1}}%
  \fi
  \chaptermark{#1}%
  \@makechapterhead{#2}%
  \par % see the note above \@makechapterhead
  \@afterheading}

% Unnumbered chapters (\chapter*, used for References)
\def\@schapter#1{%
  \njit@checktitle{chapter*}{#1}%
  \@makeschapterhead{#1}%
  \par % see the note above \@makechapterhead
  \@afterheading}

% Heading layout for numbered chapters (centered, bold, uppercase)
% The first paragraph after a chapter heading is flush left (GSO), whether
% or not a blank line separates it from \chapter or \label. Since LaTeX
% 2024-11-01, the end of a center environment redefines \par to cancel the
% flush-left setting, and that redefinition survives the heading group; a
% blank line before the text then triggers it and indents the paragraph.
% The heads no longer use a center environment, but a package or an older
% copy of \@makechapterhead might, so \@chapter and \@schapter still call
% \par right after the heading (it uses up such a redefinition and
% otherwise does nothing), and only then call \@afterheading.
\def\@makechapterhead#1{%
  {\parindent \z@ \normalfont \singlespacing \centering \bfseries
    \ifnum \c@secnumdepth >\m@ne
      \@chapapp\space \thechapter\par
      \vskip 8\p@
    \fi
    \MakeUppercase{#1}\par
    \nobreak \njit@headskip
    \vskip 30\p@
  }}

% Heading layout for unnumbered chapters
\def\@makeschapterhead#1{%
  {\parindent \z@ \normalfont \singlespacing \centering \bfseries
    \MakeUppercase{#1}\par
    \nobreak \njit@headskip
    \vskip 20\p@
  }}

% The chapter heads and the front-matter page titles used to be set in a
% center environment. With PDF tagging on (see main.tex), LaTeX tags a
% center environment as a block of its own, which breaks the heading
% structure, so they now use \centering. \njit@headskip adds the space
% that the end of the center environment used to add (\topsep plus
% \partopsep, unless more space is already there), so every page looks
% exactly as before.
\def\njit@headskip{\skip@\glueexpr\topsep+\partopsep\relax
  \ifdim\lastskip<\skip@ \vskip-\lastskip \vskip\skip@ \fi}

% Headings that run over one line are single-spaced (GSO). An X.x heading
% has one blank (double-spaced) line above it; X.x.x, X.x.x.x, and
% X.x.x.x.x headings have none, so they sit on the next line (GSO).
% The headings use \setstretch{1}, not \singlespacing, which would add a
% line of space above them. The before-skips are negative, which also keeps
% the first paragraph after the heading flush left.
% A heading line is \njit@entrysep (one single-spaced line) below the line
% before it, so each before-skip adds what is missing to reach the
% double-spaced \baselineskip (one line) or twice it (one blank line).
% Levels 3 and 5 have the same space below as above (GSO): the text that
% follows starts one double-spaced line below, so the after-skip is 1sp,
% the smallest value that still puts the text on a new line.

% Section headings (level 2, X.x): centered, bold
\renewcommand\section{\@startsection{section}{1}{\z@}%
  {-\dimexpr2\baselineskip-\njit@entrysep\relax \@plus -2\p@}%
  {2.3ex \@plus .2ex}%
  {\normalfont\normalsize\bfseries\centering\setstretch{1}}}

% Subsection headings (level 3, X.x.x): flush left, bold
\renewcommand\subsection{\@startsection{subsection}{2}{\z@}%
  {-\dimexpr\baselineskip-\njit@entrysep\relax \@plus -1\p@}%
  {1sp}%
  {\normalfont\normalsize\bfseries\setstretch{1}}}

% Level 4 (subsubsection, X.x.x.x): bold, sentence case, ends with a period,
% text continues on the same line after a tab (0.5 in, GSO). Not in the TOC.
% It runs into a double-spaced paragraph, so it needs no extra space above.
\newcommand\njit@subsubsection{\@startsection{subsubsection}{3}{\z@}%
  {-1sp}%
  {-0.5in}%
  {\normalfont\normalsize\bfseries}}
% Level 5 (paragraph, X.x.x.x.x): italic, not bold, sentence case, ends with
% a period, text begins on the next line. Not in the TOC.
\newcommand\njit@paragraph{\@startsection{paragraph}{4}{\z@}%
  {-\dimexpr\baselineskip-\njit@entrysep\relax \@plus -1\p@}%
  {1sp}%
  {\normalfont\normalsize\itshape\setstretch{1}}}
% The class adds the closing period; do not type one in the title.
\def\njit@periodhead#1#2{\@ifstar{\njit@periodhead@s{#1}{#2}}%
  {\@ifnextchar[{\njit@periodhead@o{#1}{#2}}{\njit@periodhead@n{#1}{#2}}}}
\def\njit@periodhead@s#1#2#3{\njit@checktitle{#2*}{#3}#1*{#3.}}
\def\njit@periodhead@o#1#2[#3]#4{\njit@checktitle{#2}{#4}#1[{#3}]{#4.}}
\def\njit@periodhead@n#1#2#3{\njit@checktitle{#2}{#3}#1[{#3}]{#3.}}
\renewcommand\subsubsection{\njit@periodhead\njit@subsubsection{subsubsection}}
\renewcommand\paragraph{\njit@periodhead\njit@paragraph{paragraph}}

% Check the title of every numbered heading below the chapter level
\let\njit@orig@sect\@sect
\def\@sect#1#2#3#4#5#6[#7]#8{%
  \njit@checktitle{#1}{#8}%
  \njit@orig@sect{#1}{#2}{#3}{#4}{#5}{#6}[{#7}]{#8}}
% Unnumbered headings below the chapter level (\section*, \subsection*,
% \subsubsection*, \paragraph*) are not allowed by the GSO. Their titles are
% printed in red and a warning naming the line goes to the log, so they are
% easy to find and fix. \chapter* (used for front matter and References) is
% not affected.
\let\njit@orig@ssect\@ssect
\def\@ssect#1#2#3#4#5{%
  \njit@checktitle{section*}{#5}%
  \ClassWarning{njit_thesis}{Unnumbered heading `#5'.^^J%
    NJIT does not allow unnumbered sections; its title is printed^^J%
    in red. Remove the * to number it}%
  \njit@orig@ssect{#1}{#2}{#3}{#4}{\njit@red{#5}}}
\def\njit@red{\textcolor{red}}

% =============================================================
% 6. Table of Contents, List of Figures, and List of Tables
% =============================================================
% Column header line ("Chapter ... Page"), typeset when used so that it
% picks up whatever text font the preamble selects.
\newcommand{\njit@colhead}[2]{\hbox to\textwidth{\njit@artifact{\bfseries #1\hfil #2}}}

% Multi-page continuation headers, "(Continued)" in bold (GSO).
% The kernel inserts \@texttop at the top of each page's text after the page
% has already been broken, so a header added there would overflow a full
% page. From the second page on, \textheight shrinks by the header's height
% and the text block moves down by the same amount (via \headsep), so the
% header fills that space and the footer does not move.
\newbox\njit@contbox
\newdimen\njit@contht
\newif\ifnjit@contsqueezed
\newif\ifnjit@contshifted
% #1 = list name, #2 = column header (may be empty)
\newcommand{\njit@begincontinued}[2]{%
  % No center environment or \singlespacing here: both add space above the
  % header, which would push it below the 1 in top margin.
  \global\setbox\njit@contbox\vbox{%
    \njit@tagstop
    \hsize\textwidth \linewidth\textwidth \parindent\z@ \normalfont
    \setstretch{1}\bfseries\centering
    \vbox to\topskip{\vfil\hbox to\hsize{\hfil #1\hfil}}%
    \vskip 2pt
    (Continued)\par
    \ifx\relax#2\relax\else \vskip 8pt \noindent #2\par\fi
    \vspace{2ex}}%
  \global\njit@contht\ht\njit@contbox
  \global\let\@texttop\njit@contfirst}
\def\njit@contfirst{% runs while the first page of the list is assembled
  \global\advance\textheight-\njit@contht
  \global\@colroom\textheight % longtable resets \vsize from \@colroom
  \global\njit@contsqueezedtrue
  \global\let\@texttop\njit@contnext}
\def\njit@contnext{% runs on each later page of the list
  \ifnjit@contshifted\else
    \global\advance\headsep\njit@contht
    \global\njit@contshiftedtrue
  \fi
  \vskip-\njit@contht \njit@contcopy}
% The repeated header is decoration: with tagging on, it is marked as an
% artifact so that a screen reader does not read it on every page.
\ExplSyntaxOn
\cs_new_protected:Npn \njit@contcopy
  {
    \bool_lazy_and:nnTF
      { \cs_if_exist_p:N \tag_if_active_p: } { \tag_if_active_p: }
      {
        \sys_if_engine_pdftex:TF
          { % in the output routine: write the marks directly
            \tex_pdfliteral:D page {/Artifact~BMC}
            \copy\njit@contbox
            \tex_pdfliteral:D page {EMC}
          }
          { \tag_mc_begin:n { artifact } \copy\njit@contbox \tag_mc_end: }
      }
      { \copy\njit@contbox }
  }
\ExplSyntaxOff
\newcommand{\njit@endcontinued}{%
  \clearpage
  \global\let\@texttop\relax
  \ifnjit@contsqueezed
    \global\advance\textheight\njit@contht
    \global\njit@contsqueezedfalse
  \fi
  \ifnjit@contshifted
    \global\advance\headsep-\njit@contht
    \global\njit@contshiftedfalse
  \fi
  \global\@colht\textheight
  \global\@colroom\textheight
  \global\vsize\textheight}

% [#1] = space after the heading block (default 2ex), #2 = heading,
% #3 = material below the heading, #4 = column header repeated on
% continuation pages (may be empty). Front matter is not listed in the TOC.
\newcommand{\njit@listheading}[4][2ex]{%
  \clearpage
  \thispagestyle{plain}%
  \ifdefined\njit@listbm \njit@bookmark{\njit@listbm}\else \njit@bookmark{#2}\fi
  \global\let\njit@listbm\@undefined
  {\parindent\z@ \normalfont \centering \bfseries
    \njit@starttitle{#2}#2\par\njit@stoptitle
    #3%
    \njit@headskip}%
  \par\vspace{#1}%
  \njit@begincontinued{#2}{#4}}

% Each entry of these lists is a link to its page, so a cross-reference
% inside a caption (\cref{fig:a}) is printed without its own link there:
% a link inside a link confuses screen readers.
\def\njit@nolinks{%
  \ifdefined\cref \let\njit@cref\cref \def\cref{\njit@cref*}\fi
  \ifdefined\Cref \let\njit@Cref\Cref \def\Cref{\njit@Cref*}\fi
  \ifdefined\hyperref \let\njit@ref\ref \def\ref{\njit@ref*}\fi}

% \njit@makelist{bookmark}{heading}{column name}{file extension}: the
% Table of Contents and the Lists of Tables, Figures, and Algorithms, with
% the column header "column name ... Page" under the heading and on every
% continuation page.
\newcommand{\njit@makelist}[4]{%
  \def\njit@listbm{#1}%
  \njit@listheading{#2}{\vskip 10pt\njit@colhead{#3}{Page}}{\njit@colhead{#3}{Page}}%
  {\singlespacing\emergencystretch=2.5em \njit@nolinks\@starttoc{#4}}%
  \njit@endcontinued}

\renewcommand\tableofcontents{%
  \njit@makelist{Table of Contents}{\contentsname}{Chapter}{toc}}
\renewcommand\listoffigures{%
  \njit@makelist{List of Figures}{\listfigurename}{Figure}{lof}}
\renewcommand\listoftables{%
  \njit@makelist{List of Tables}{\listtablename}{Table}{lot}}

% List of Algorithms, for the algorithm environment of the algorithm
% package (loaded in packages.tex), in the same format as the other lists
\AtBeginDocument{%
  \@ifundefined{listofalgorithms}{}{%
    \let\l@algorithm\l@figure
    \renewcommand\listofalgorithms{%
      \njit@makelist{List of Algorithms}{LIST OF ALGORITHMS}{Algorithm}{loa}}}}

\renewcommand{\@pnumwidth}{2.5em}
\renewcommand{\@tocrmarg}{3.5em}

% Entries: dot leaders, plain page numbers, one blank line between entries.
% The \njit@tochook calls let LaTeX's PDF tagging mark each entry as a
% reference to its heading and skip the dot leaders; without tagging they
% do nothing.
\def\@dottedtocline#1#2#3#4#5{%
  \ifnum #1>\c@tocdepth \else
    \vskip \z@ plus .2pt
    {\leftskip #2\relax \rightskip \@tocrmarg \parfillskip -\rightskip
     \parindent #2\relax\@afterindenttrue
     \interlinepenalty\@M
     \leavevmode
     \@tempdima #3\relax \advance\leftskip \@tempdima
     \advance\leftskip 1em \hbox{}\hskip -\leftskip
     \njit@tochook{text/before}{#1}{#4}{#5}%
     {#4}%
     \njit@tochook{text/after}{#1}{#4}{#5}%
     \nobreak
     \njit@tocleaders{\leaders\hbox{$\m@th \mkern \@dotsep mu.\mkern \@dotsep mu$}\hfill}%
     \nobreak
     \hbox to\@pnumwidth{\hfil\normalfont
       \njit@tochook{page/before}{#1}{#4}{#5}%
       #5%
       \njit@tochook{page/after}{#1}{#4}{#5}}%
     \par\vskip\njit@entrysep}%
  \fi}
\ifdefined\UseHookWithArguments
  \def\njit@tochook#1#2#3#4{%
    \UseHookWithArguments{contentsline/#1}{4}{#2}{#3}{#4}%
      {\@contentsline@destination}}
\else
  \def\njit@tochook#1#2#3#4{}
\fi
\ifdefined\SuspendTagging
  \def\njit@tocleaders#1{%
    \UseTaggingSocket{toc/leaders/before}\SuspendTagging{toc/leaders}%
    #1%
    \ResumeTagging{toc/leaders}\UseTaggingSocket{toc/leaders/after}}
\else
  \def\njit@tocleaders#1{#1}
\fi
\providecommand\@contentsline@destination{}

\def\l@chapter{\@dottedtocline{1}{0pt}{1.8em}}
\def\l@section{\@dottedtocline{1}{1.8em}{2.4em}}
\def\l@subsection{\@dottedtocline{2}{4.2em}{3.2em}}
\def\l@subsubsection{\@dottedtocline{3}{7.4em}{4.2em}}
\def\l@paragraph{\@dottedtocline{4}{10em}{5em}}
\def\l@subparagraph{\@dottedtocline{5}{12em}{6em}}
\def\l@figure{\@dottedtocline{1}{0pt}{2.8em}}
\let\l@table\l@figure
\def\l@appendix{\@dottedtocline{1}{0pt}{7.5em}}
\def\toclevel@appendix{0}% bookmark level for hyperref

% =============================================================
% 7. Front matter: data commands
% =============================================================
% Used in biography.tex, approval.tex, and main.tex. Each command stores
% its argument; section 8 prints the pages.

% Graduation month and year (May, August, or December), shown on the title
% page, copyright page, and biographical sketch; not the defense date.
\newcommand{\graduationdate}[2]{\gdef\njit@gradmonth{#1}\gdef\njit@gradyear{#2}}
\def\njit@gradmonth{May}
\def\njit@gradyear{2026}

\newcommand{\department}[1]{\def\njit@department{#1}}
\newcommand{\thisdegree}[1]{\def\njit@thisdegree{#1}}
\newcommand{\institute}[1]{\def\njit@institute{#1}}
\newcommand{\major}[1]{\def\njit@major{#1}}
% Degree level printed after "Degree:" in the biographical sketch
\newcommand{\degreelevel}[1]{\def\njit@degreelevel{#1}}
\ifnjit@thesis
  \def\njit@doctype{Thesis}
  \def\njit@degreelevel{Master of Science}
\else
  \def\njit@doctype{Dissertation}
  \def\njit@degreelevel{Doctor of Philosophy}
\fi

% Defaults
\def\njit@department{Department of Mathematical Sciences}
\def\njit@thisdegree{Doctor of Philosophy in Mathematical Sciences}
\def\njit@institute{New Jersey Institute of Technology and \par Rutgers, The State University of New Jersey---Newark}
\def\njit@major{Mathematical Sciences}

% \njit@addtolist{list}{flag}{A}{B} appends the pair {A}{B} to the
% comma-separated list \njit@<list> and sets \ifnjit@<flag> true. The
% page generators of section 8 walk the list with \@for.
\def\njit@addtolist#1#2#3#4{%
  \expandafter\ifx\csname ifnjit@#2\expandafter\endcsname\csname iftrue\endcsname
    \expandafter\g@addto@macro\csname njit@#1\endcsname{,{{#3}{#4}}}%
  \else
    \expandafter\gdef\csname njit@#1\endcsname{{{#3}{#4}}}%
    \global\csname njit@#2true\endcsname
  \fi}

% Advisor: \advisor{Name}{Title, Institution}
\def\advisor#1#2{\gdef\njit@advisorname{#1}\gdef\njit@advisortitle{#2}}
\def\njit@advisorname{\@latex@warning@no@line{No advisor given}}
\def\njit@advisortitle{\@latex@warning@no@line{No advisor title given}}

% Optional co-advisor(s): \coadvisor{Name}{Title, Institution}. When one is
% given, the advisor's line also reads "Co-advisor" (lowercase a, GSO),
% and the co-advisors are listed right after the advisor, before the
% committee members.
\newif\ifnjit@coadvisors
\def\njit@coadvisors{}
\newcommand{\coadvisor}[2]{\njit@addtolist{coadvisors}{coadvisors}{#1}{#2}}

% Committee members: \member{Name}{Title, Institution}
\newif\ifnjit@members
\def\njit@committee{}
\newcommand{\member}[2]{\njit@addtolist{committee}{members}{#1}{#2}}

% Degrees for the biographical sketch:
%   \degreeearned{Degree}{University, City, State, Year}
\newif\ifnjit@degrees
\def\njit@degrees{}
\newcommand{\degreeearned}[2]{\njit@addtolist{degrees}{degrees}{#1}{#2}}

% Abstract: \abstract{...} in main.tex. This replaces the abstract
% environment of the report class; using \begin{abstract} stops the build
% with an explanation instead of silently losing the text.
\long\def\njit@setabstract#1{\gdef\njit@abstract{#1}}
\def\abstract{\@ifnextchar\bgroup\njit@setabstract\njit@abstractenv}
\def\njit@abstractenv{%
  \ClassError{njit_thesis}%
    {Use \string\abstract{...}, not \string\begin{abstract}}%
    {Put your abstract in abstract.tex. main.tex includes it with^^J%
     \string\abstract{\string\input{abstract}}, and \string\initthesis\space prints it.}}
\let\endabstract\relax
\def\njit@abstract{\@latex@warning@no@line{No abstract given}}

% Dedication, acknowledgment, and glossary text (each optional)
\long\def\dedication#1{\gdef\njit@dedication{#1}}
\long\def\acknowledgment#1{\gdef\njit@acknowledgment{#1}}
\long\def\glossaryofterms#1{\gdef\njit@glossaryofterms{#1}}

% =============================================================
% 8. Front matter: page generators
% =============================================================
% Initialize all standard front matter in NJIT prescribed order
\newcommand{\initthesis}{%
  \njit@pdfinfo
  \njit@problemreport % see section 13; only when there are problems
  \makeabstract
  \maketitle
  \makecopyright
  \makeapproval
  \makebiography
  \makededication
  \makeacknowledgment
}

% Copy the title and author into the PDF's document properties (used by
% ProQuest, library catalogs, and screen readers) when hyperref is loaded.
% Done here, not in the preamble, because \title and \author are set in
% biography.tex, after \begin{document}. The template version goes in the
% Creator property (Acrobat's "Application", Preview's "Content creator"),
% which also overrides any pdfcreator a student sets in the preamble. If
% hyperref is not loaded, pdfTeX's \pdfinfo still records the version, and
% the language and the title display are set directly.
\newcommand{\njit@pdfcreator}{LaTeX with the NJIT thesis template, version \njit@version}
\newcommand{\njit@pdfinfo}{%
  \ifdefined\hypersetup
    \hypersetup{pdftitle={\@title},pdfauthor={\@author},
      pdfcreator={\njit@pdfcreator}}%
  \else\ifdefined\pdfinfo
    \pdfinfo{/Creator (\njit@pdfcreator)}%
    \pdfcatalog{/Lang (en-US) /ViewerPreferences << /DisplayDocTitle true >>}%
  \fi\fi}

% 1. Abstract Page
\newcommand{\makeabstract}{%
  \clearpage
  \pagestyle{empty}%
  \pagenumbering{Alph}%
  \njit@bookmark{Abstract}%
  {\parindent\z@ \normalfont \singlespacing \centering \bfseries
    \njit@starttitle{Abstract}ABSTRACT\par\njit@stoptitle
    \vskip 15pt
    \MakeUppercase{\@title}\par
    \vskip 15pt
    by \par \@author\par
    \vskip 15pt
    \njit@headskip}%
  \par\@afterindentfalse\@afterheading
  \njit@abstract
  \clearpage
  \pagestyle{plain}%
}

% 2. Title Page
\renewcommand{\maketitle}{%
  \clearpage
  \thispagestyle{empty}%
  \pagenumbering{roman}%
  \setcounter{page}{1}%
  \njit@bookmark{Title Page}%
  \begin{center}
    \singlespacing\bfseries
    \MakeUppercase{\@title}\par
    \vskip 2.5in
    by\par
    \@author\par
    \vfill
    A \njit@doctype\par
    Submitted to the Faculty of\par
    \njit@institute\par
    in Partial Fulfillment of the Requirements for the Degree of\par
    \njit@thisdegree\par
    \vskip 18pt
    \njit@department\par
    \vskip 18pt
    \njit@gradmonth~\njit@gradyear
  \end{center}%
  \clearpage
}

% 3. Copyright Page (dissertations only; a master's thesis has a blank page)
\newcommand{\makecopyright}{%
  \clearpage
  \thispagestyle{empty}%
  \ifnjit@thesis
    \null
  \else
  \njit@bookmark{Copyright}%
  \begin{center}
    \vspace*{3.0in}
    Copyright \copyright\ \njit@gradyear\ by \@author\par
    ALL RIGHTS RESERVED
  \end{center}%
  \fi
  \clearpage
}

% 4. Approval Page
% Signature line. It is drawn with \vrule, not \rule: from LaTeX 2026-11
% on, \rule tags itself as decoration and then reopens ordinary content,
% which leaves untagged content on the page with tagging on.
\def\njit@sigrule{\leavevmode\hbox{\vrule \@width\textwidth \@height 1.5\p@ \@depth\z@}}
\newcommand{\makeapproval}{%
  \clearpage
  \thispagestyle{empty}%
  \njit@bookmark{Approval Page}%
  {\parindent\z@ \normalfont \singlespacing \centering \bfseries
    \njit@starttitle{Approval Page}APPROVAL PAGE\par\njit@stoptitle
    \vskip 15pt
    \MakeUppercase{\@title}\par
    \vskip 15pt
    \@author\par
    \njit@headskip}%
  \vskip 0.4in
  {\singlespacing\raggedright\parindent\z@
    \njit@artifactpar{\njit@sigrule}%
    \njit@advisorname, \njit@doctype\ \ifnjit@coadvisors Co-advisor\else Advisor\fi \hfill Date\par
    \njit@advisortitle\par
    \ifnjit@coadvisors
      \@for \njit@mem:=\njit@coadvisors \do{%
        \vfill
        \njit@artifactpar{\njit@sigrule}%
        \expandafter\njit@printonecoadvisor\njit@mem
      }%
    \fi
    \ifnjit@members
      \@for \njit@mem:=\njit@committee \do{%
        \vfill
        \njit@artifactpar{\njit@sigrule}%
        \expandafter\njit@printonemember\njit@mem
      }%
    \fi
    \vskip 0.8in
  }%
  \clearpage
}
\def\njit@printonecoadvisor#1#2{%
  #1, \njit@doctype\ Co-advisor \hfill Date\par
  #2\par
}
\def\njit@printonemember#1#2{%
  #1, Committee Member \hfill Date\par
  #2\par
}

% 5. Biographical Sketch
\newcommand{\makebiography}{%
  \clearpage
  \thispagestyle{plain}%
  \njit@bookmark{Biographical Sketch}%
  {\parindent\z@ \normalfont \centering \bfseries
    \njit@starttitle{Biographical Sketch}BIOGRAPHICAL SKETCH\par\njit@stoptitle
    \njit@headskip}%
  \vspace{10pt}
  \begin{tabbing}
    \hskip 1.5in \= \kill
    \njit@tabtext{\bfseries Author:} \> \njit@tabtext{\@author} \\
    \njit@tabtext{\bfseries Degree:} \> \njit@tabtext{\njit@degreelevel} \\
    \njit@tabtext{\bfseries Date:} \> \njit@tabtext{\njit@gradmonth~\njit@gradyear} \\
  \end{tabbing}
  \par\noindent {\bfseries Undergraduate and Graduate Education:}
  \printdegrees
  \begin{tabbing}
    \hskip 1.5in \= \kill
    \njit@tabtext{\bfseries Major:} \> \njit@tabtext{\njit@major}
  \end{tabbing}
  \printmypublications
  \clearpage
}

% With no \degreeearned, the list is left out (an empty itemize would stop
% the build with "missing \item") and the log says so.
\def\printdegrees{%
  \ifnjit@degrees
    \begin{itemize}
      \singlespacing
      \@for \njit@deg:=\njit@degrees \do{%
        \expandafter\njit@printonedegree\njit@deg
      }%
    \end{itemize}%
  \else
    \par
    \ClassWarning{njit_thesis}{No \protect\degreeearned\space given for the
      Biographical Sketch}%
  \fi
}
\def\njit@printonedegree#1#2{%
  \item #1\par
  #2
}

% Presentations and publications: entries of references.bib with
% keywords = {me}, newest first (biblatex refsection). The list has no
% heading of its own (heading=none): the line above it is the heading.
\newcommand{\printmypublications}{%
  \par\bigskip\noindent {\bfseries Presentations and Publications:}\par
  \ifdefined\printbibliography
    \begin{refsection}
      \nocite{*}
      \newrefcontext[sorting=ydnt]% most recent first
      \printbibliography[keyword={me},heading=none,env=njitpubs]
    \end{refsection}
  \fi
}

% 6. Dedication Page
\newcommand{\makededication}{%
  \ifdefined\njit@dedication
    \clearpage
    \thispagestyle{plain}%
    \njit@bookmark{Dedication}%
    \begingroup
    \singlespacing
    \begin{center}
      \vspace*{3.0in}
      \begin{minipage}{4.5in}
        \njit@dedication
      \end{minipage}
    \end{center}%
    \clearpage
    \endgroup
  \fi
}

% 7. Acknowledgments Page
\newcommand{\makeacknowledgment}{%
  \ifdefined\njit@acknowledgment
    \clearpage
    \thispagestyle{plain}%
    \njit@bookmark{Acknowledgments}%
    {\parindent\z@ \normalfont \centering \bfseries
      \njit@starttitle{Acknowledgments}ACKNOWLEDGMENTS\par\njit@stoptitle
      \vskip 20\p@
      \njit@headskip}%
    \par\@afterindentfalse\@afterheading
    \njit@acknowledgment
    \clearpage
  \fi
}

% =============================================================
% 9. List of Symbols and Glossary of Terms
% =============================================================
% Both are optional and print after the List of Figures. Each prints
% nothing if its text was never given.
\newcommand{\symheadingname}{LIST OF SYMBOLS}
\long\def\symbols#1{\gdef\njit@symbols{#1}}

\newcommand{\makelistofsymbols}{%
  \ifdefined\njit@symbols
    \def\njit@listbm{List of Symbols}\njit@listheading{\symheadingname}{\vskip 10pt}{}%
    {\singlespacing \njit@symbols}%
    \njit@endcontinued
  \fi
}

\newcommand{\makeglossaryofterms}{%
  \ifdefined\njit@glossaryofterms
    \def\njit@listbm{Glossary of Terms}\njit@listheading[0pt]{GLOSSARY OF TERMS}{\vskip 20\p@}{}%
    {\singlespacing \njit@glossaryofterms}%
    \njit@endcontinued
  \fi
}

% Two-column table for the List of Symbols and Glossary of Terms (GSO: "a
% simple table with two columns"). Usage, in listofsymbols.tex:
%   \begin{symboltable}
%   \sym{$E$}{Energy of a physical system}
%   \end{symboltable}
% Rows are single-spaced, with one blank line between rows, and the table
% breaks across pages. Optional argument: width of the symbol column.
\newlength{\njit@symcolwidth}
\newenvironment{symboltable}[1][1.25in]{%
  \setlength{\njit@symcolwidth}{#1}%
  \singlespacing
  \setlength{\LTpre}{\z@}\setlength{\LTpost}{\z@}%
  \def\sym##1##2{##1 & ##2 \\ \noalign{\vskip\njit@entrysep}}%
  \longtable{@{}>{\raggedright\arraybackslash}p{\njit@symcolwidth}
    >{\raggedright\arraybackslash}p{\dimexpr\textwidth-\njit@symcolwidth-2\tabcolsep\relax}@{}}%
}{%
  \endlongtable
}

% Same layout for the Glossary of Terms, with \term{term}{definition} rows
% and a wider first column (default 1.5in).
\newenvironment{glossarytable}[1][1.5in]{%
  \def\term##1##2{\sym{##1}{##2}}%
  \symboltable[#1]%
}{%
  \endsymboltable
}

% Rules with PDF tagging on. LaTeX does not yet mark the rules of tables
% (\hline, the | of a column, booktabs' \toprule, \midrule, \bottomrule) or
% of ruled floats (the algorithm environment) as decoration, which
% accessibility checkers report as untagged content. With tagging on, the
% class marks them. Without tagging nothing changes.
\ExplSyntaxOn
\AddToHook{begindocument}{
  \bool_lazy_and:nnT
    { \cs_if_exist_p:N \tag_if_active_p: } { \tag_if_active_p: }
    { \njit@tagrules }
}
\ExplSyntaxOff
\def\njit@tagrules{%
    \def\vline{\njit@artrule{\vrule \@width \arrayrulewidth}}%
    \def\hline{%
      \noalign{\ifnum0=`}\fi\njit@artrule{\hrule \@height \arrayrulewidth}%
      \futurelet\reserved@a\@xhline}%
    \ifdefined\@BTnormal
      \def\@BTnormal{%
        \njit@artrule{{\CT@arc@\hrule\@height\@thisrulewidth}}%
        \futurenonspacelet\@tempa\@BTendrule}%
    \fi
    \ifdefined\fs@ruled
      \let\njit@fs@ruled\fs@ruled
      \def\fs@ruled{\njit@fs@ruled
        \edef\@fs@pre{\noexpand\njit@artrule{\unexpanded\expandafter{\@fs@pre}}}%
        \edef\@fs@post{\noexpand\njit@artrule{\unexpanded\expandafter{\@fs@post}}}%
        \edef\@fs@mid{\noexpand\njit@artrule{\unexpanded\expandafter{\@fs@mid}}}}%
    \fi}

% Tables with PDF tagging on. The first row of every table is tagged as
% its header row (the column headings, as GSO tables have), so a screen
% reader can announce each cell with its heading. For a table without
% column headings, type \tagpdfsetup{table/header-rows={}} just before it,
% inside the table environment. Without tagging nothing changes.
\ExplSyntaxOn
\AddToHook{begindocument}
  {
    \cs_if_exist:NT \l__tbl_header_rows_clist
      { \tagpdfsetup{table/header-rows=1} }
  }
\cs_new_protected:Npn \njit@headerrows #1
  {
    \cs_if_exist:NT \l__tbl_header_rows_clist
      { \tagpdfsetup{table/header-rows={#1}} }
  }
% In the List of Symbols and Glossary of Terms the first column (the
% symbol or term) is the header of its row, so a screen reader announces
% each meaning with its symbol and Acrobat's "Tables should have headers"
% check passes.
\cs_new_protected:Npn \njit@headercolumns #1
  {
    \cs_if_exist:NT \l__tbl_header_columns_clist
      { \tagpdfsetup{table/header-columns={#1}} }
  }
\AddToHook{env/symboltable/begin}{\njit@headerrows{}\njit@headercolumns{1}}
\AddToHook{env/glossarytable/begin}{\njit@headerrows{}\njit@headercolumns{1}}
% A long table (longtable environment): the row of column headings is a
% header row, and so is the caption row above it if the table has a
% \caption. A table with \endfirsthead or \endhead (as the guide's long
% tables have) uses those rows as its header rows instead. Whether there
% is a caption is known only after the first row, so the second header row
% is \njit@ltsecondrow, which a caption sets to 2; LaTeX reads it when the
% table ends, and row 0 does not exist, so it adds nothing.
\def\njit@ltsecondrow{0}
\AddToHook{env/longtable/begin}
  {\gdef\njit@ltsecondrow{0}\njit@headerrows{1,\njit@ltsecondrow}}
\AddToHook{cmd/LT@makecaption/after}{\gdef\njit@ltsecondrow{2}}
\ExplSyntaxOff

% =============================================================
% 10. Main body and appendices
% =============================================================
% Arabic page numbering starts at Chapter 1
\newcommand{\startbody}{%
  \clearpage
  \pagestyle{plain}%
  \pagenumbering{arabic}%
  \setcounter{page}{1}%
}

\newif\ifnjit@appendix

% Cross-references to appendices. cleveref (loaded in packages.tex) is
% meant to call a chapter after \appendix an "Appendix", and a section in
% it a "subappendix". Since LaTeX 2024, LaTeX's own fix for cleveref
% records every \label from the counter's name, so \cref printed
% "Chapter B" for Appendix B. \crefalias tells both versions of the code
% which name to use. With several appendices, \cref prints "Appendix A"
% for an appendix and "Appendix A.2" for a section in it (cleveref's
% default names). With a single appendix (\oneappendix), \cref prints
% "the Appendix", since its heading has no letter, and "Section A.2" for
% a section in it.
\def\njit@crefappendix{%
  \ifdefined\crefalias
    \crefalias{chapter}{appendix}%
    \crefalias{section}{subappendix}%
    \crefalias{subsection}{subsubappendix}%
  \fi}
\def\njit@crefoneappendix{%
  \ifdefined\crefalias
    \crefalias{chapter}{oneappendix}%
    \crefalias{section}{section}%
    \crefalias{subsection}{subsection}%
  \fi}
% The format for "the Appendix" (#2 and #3 start and end the link). Set at
% the start of the document, unless packages.tex sets its own.
\AtBeginDocument{%
  \ifdefined\crefformat
    \@ifundefined{cref@oneappendix@format}{%
      \crefformat{oneappendix}{the~#2Appendix#3}%
      \Crefformat{oneappendix}{The~#2Appendix#3}%
      \crefname{oneappendix}{Appendix}{Appendices}%
      \Crefname{oneappendix}{Appendix}{Appendices}}{}%
  \fi}

% For multiple appendices: \appendix then \chapter{Title}, lettered A, B, ...
\renewcommand\appendix{%
  \par
  \setcounter{chapter}{0}%
  \setcounter{section}{0}%
  \njit@appendixtrue
  \njit@crefappendix
  \gdef\@chapapp{\appendixname}%
  \gdef\thechapter{\@Alph\c@chapter}%
}

% For a single appendix: \oneappendix{Title}
% NJIT requires that a single appendix has no letter label (not
% "Appendix A", just "APPENDIX").
\newcommand{\oneappendix}[1]{%
  \par
  \njit@checktitle{oneappendix}{#1}%
  \njit@appendixtrue
  \njit@crefoneappendix
  \gdef\@chapapp{\appendixname}%
  \gdef\thechapter{\@Alph\c@chapter}%
  \clearpage
  \thispagestyle{plain}%
  \setcounter{chapter}{0}%
  \refstepcounter{chapter}% chapter A: resets per-chapter counters, sets \label target
  \chaptermark{#1}%
  % TOC line "APPENDIX  TITLE", no colon (GSO), aligned like APPENDIX A
  \addcontentsline{toc}{appendix}{\protect\numberline{\njit@bmappendix}\njit@tocupper{#1}}%
  {\parindent\z@ \normalfont \singlespacing \centering \bfseries
    \njit@starttitle{Appendix: #1}APPENDIX\par
    \vskip 12pt
    \MakeUppercase{#1}\par\njit@stoptitle
    \nobreak\njit@headskip}%
  \par\nobreak\vskip 30\p@
  \@afterindentfalse\@afterheading
}

% Supplementary files: files such as videos, data, or software archives
% uploaded to ProQuest with the dissertation are listed in the LAST
% appendix, lettered like the others (GSO). Start it with
% \chapter{Supplementary Files} (or \oneappendix{...} if it is the only
% appendix), then a short introduction and a supplementaryfiles table:
%   \begin{supplementaryfiles}
%     \suppfile{file name}{description}
%   \end{supplementaryfiles}
% Short text such as computer code may follow the table.
% Two-column list of the supplementary files: file name and description,
% single-spaced, one blank line between files; it can break across pages.
\newenvironment{supplementaryfiles}{%
  \par\setstretch{1}%
  \longtable{@{}>{\raggedright\arraybackslash}p{0.34\linewidth}
              >{\raggedright\arraybackslash}p{\dimexpr0.66\linewidth-2\tabcolsep\relax}@{}}
  \textbf{File} & \textbf{Description} \\[\njit@entrysep]
  \endhead}%
  {\endlongtable}
\newcommand{\suppfile}[2]{\texttt{#1} & #2 \\[\njit@entrysep]}

% =============================================================
% 11. Footnotes and utility macros
% =============================================================
\renewcommand\footnoterule{%
  \kern-3\p@
  \vskip 10pt
  \njit@artrule{\hrule \@width .4\columnwidth}%
  \kern 2.6\p@}

\renewcommand\@makefntext[1]{%
  \parindent 1em%
  \noindent
  \hb@xt@0.4em{\hss\@makefnmark}#1}

% Theorems that share a counter, such as \newtheorem{lemma}[theorem]{Lemma}.
% cleveref (loaded in packages.tex) starts them with its own copy of the
% amsthm code. With LaTeX 2025-11 that copy records the counter's name,
% so \cref printed "Theorem 3.1" for a lemma or definition; with tagging
% on it also stops the build with "Something's wrong--perhaps a missing
% \item". Instead, tell cleveref that the counter belongs to this kind of
% theorem (\crefalias, local to the environment) and use amsthm's own
% code. Newer LaTeX does not take this path, so nothing changes there.
\AddToHook{package/cleveref/after}{\AtBeginDocument{%
  \ifdefined\cref@thmoptarg
    \def\cref@thmoptarg[#1]#2#3#4{\crefalias{#3}{#1}\cref@thmnoarg{#2}{#3}{#4}}%
  \fi}}
% LaTeX's tagging versions of theorems and proofs space them a little
% differently: they add \partopsep above a theorem but not above a
% proof, and \parsep around displayed equations, and the first line of a
% proof is indented after "Proof.". Put the spacing back so the pages
% look the same with and without tagging.
% (With tagging, a \label right after \begin{theorem} would also add a
% space after the theorem's heading.)
\def\njit@thmlabelspace{\@ifnextchar\label\njit@thmlabel{}}
\def\njit@thmlabel\label#1{\label{#1}\ignorespaces}
\AddToHook{package/amsthm/after}{\AtBeginDocument{%
  \def\njit@tmp{\endblockenv}%
  \ifx\@endtheorem\njit@tmp
    \let\njit@tagbegintheorem\@begintheorem
    \def\@begintheorem#1#2[#3]{\partopsep\z@ \parsep\z@
      \njit@tagbegintheorem{#1}{#2}[{#3}]\njit@thmlabelspace}%
    \AddToHook{env/proof/begin}{%
      \ifvmode\addvspace{\glueexpr 6\p@ \@plus 6\p@ + \partopsep\relax}\fi
      \parsep\z@ \AddToHookNext{para/begin}{\OmitIndent}}%
  \fi}}

% Code listings with PDF tagging on. Before LaTeX 2026-11, LaTeX had no
% tagging support for the listings package (loaded in packages.tex), and
% each lstlisting broke the structure of the rest of the chapter. For those
% versions, with tagging on, the class redefines lstlisting the way the
% LaTeX team does for its own documentation: the listing becomes one
% "code" block, each line a code line, with the extra space set to zero so
% the listing is spaced almost as it is without tagging. LaTeX 2026-11 and
% later load their own support (latex-lab-listings) right after listings;
% the class then leaves listings alone, because doing it twice closes every
% listing twice and stops the build with "The number of automatic begin
% and end para hooks differ". Without tagging nothing changes.
\ExplSyntaxOn
\AddToHook{package/listings/after}[njit/listings]
  {
    \IfPackageLoadedTF { latex-lab-listings } { }
      {
        \bool_lazy_and:nnT
          { \cs_if_exist_p:N \IfInstanceExistsTF }
          { \IfInstanceExistsTF { blockenv } { quote } { \c_true_bool } { \c_false_bool } }
          {
            \cs_if_exist:NTF \SimpleBlockEnv
              { \njit@taglistings@new } % LaTeX 2026-06 to 2026-09
              { \njit@taglistings }     % LaTeX 2025-11
          }
      }
  }
% LaTeX's own listings support must be loaded first, so the test above sees it
\DeclareHookRule{package/listings/after}{latex-lab-firstaid}{before}{njit/listings}
% LaTeX 2026-06 to 2026-09: the LaTeX team's own code for its documentation
% (tagpdfdocu-patches.sty), without the parts for line numbers and captions
\cs_new_protected:Npn \njit@taglistings@new
  {
    \DeclareInstance{blockenv}{lstlisting}{std}
      {
        name                   = lstlisting ,
        tag-name               = verbatim ,
        tag-attr-class         = ,
        tagging-recipe         = standard ,
        inner-level-counter    = ,
        transparent-level      = true ,
        block-instance         = lstlisting ,
        inner-instance         = ,
        final-code             = \AssignStructureRole{para/textblock}
                                   {\UseStructureName{block/verbatim/codeline}}\ignorespaces ,
        tagging-suppress-paras = true
      }
    \DeclareInstance{block}{lstlisting-1}{std}
      { left-margin = 0pt , para-vspace = 0pt , begin-vspace = 0pt , end-vspace = 0pt }
    \DeclareInstanceCopy{block}{lstlisting-2}{lstlisting-1}
    \DeclareInstanceCopy{block}{lstlisting-3}{lstlisting-1}
    \DeclareInstanceCopy{block}{lstlisting-4}{lstlisting-1}
    \DeclareInstanceCopy{block}{lstlisting-5}{lstlisting-1}
    \DeclareInstanceCopy{block}{lstlisting-6}{lstlisting-1}
    \def\lst@EveryDisplay
      {
        \MathCollectFalse
        \ifx\lst@float\relax
          \SimpleBlockEnv{lstlisting}{}
        \else
          \SimpleBlockEnv{lstlisting}{tagging-recipe~=~standalone}
        \fi
      }
    \lst@AddToHook{PreInit}
      {
        \ifhmode
          \UseTaggingSocket{inline/begin}{tag=\UseStructureName{text/verb}}
        \fi
      }
    \lst@AddToHook{DeInit}
      {
        \ifhmode
          \UseTaggingSocket{inline/end}
        \else
          \edef\@current@float@struct{\UseName{tag_get:n}{struct_num}}
          \BlockEnvEnd
        \fi
      }
  }
% LaTeX 2025-11
\cs_new_protected:Npn \njit@taglistings
  {
    \DeclareInstance{blockenv}{lstlisting}{display}
      {
        name                   = lstlisting ,
        tag-name               = verbatim ,
        tag-attr-class         = ,
        tagging-recipe         = standard ,
        inner-level-counter    = ,
        increment-level        = false ,
        setup-code             = ,
        block-instance         = displayblock ,
        inner-instance         = ,
        final-code             = \tagpdfsetup{paratag=codeline}\ignorespaces ,
        tagging-suppress-paras = true
      }
    \lst@UserCommand\lstrenewenvironment##1##2##{
        \cs_undefine:c{##1@}
        \let\lst@arg\@empty
        \lst@XConvert{##1}\@nil
        \expandafter\lstnewenvironment@\lst@arg{##1}{##2}}
    \lstrenewenvironment{lstlisting}[2][]
      {
        \MathCollectFalse
        \UseInstance{blockenv}{lstlisting}
          {begin-vspace=0pt,begin-extra-vspace=0pt,end-vspace=0pt,end-extra-vspace=0pt}
        \lst@TestEOLChar{##2}
        \lstset{##1}
        \csname\@lst @SetFirstNumber\endcsname
      }
      {
        \@nobreakfalse
        \csname\@lst @SaveFirstNumber\endcsname
        \endblockenv
      }
  }
\ExplSyntaxOff

% =============================================================
% 12. Compatibility with older versions of this class
% =============================================================
% Nothing in the current template uses these. They are kept so documents
% written with earlier versions still compile; new documents should not
% need them.

% \bm and \trademark used to be defined here. The guide now loads the bm
% package in packages.tex and defines \trademark in macros.tex; these
% fallbacks apply only if neither is done.
\AtBeginDocument{%
  \providecommand{\bm}[1]{\boldsymbol{#1}}%
  \providecommand{\trademark}{\textsuperscript{\texttrademark}}}

% Spacing shortcuts and caption font
\newcommand{\ssp}{\singlespacing}
\newcommand{\msp}{\onehalfspacing}
\newcommand{\dsp}{\doublespacing}
\newcommand{\normalsizeADIE}{\normalsize}

% \defensedate{Month}{Day}{Year}: replaced by \graduationdate{Month}{Year}
\def\defensedate#1#2#3{\graduationdate{#1}{#3}}

% \degree: old name of \degreeearned. Defined at \begin{document} so it
% does not collide with packages such as gensymb that define \degree (the
% degree sign); in that case use \degreeearned.
\AtBeginDocument{\ifdefined\degree\else\let\degree\degreeearned\fi}

% Old names of the list generators
\let\listofsymbols\makelistofsymbols
\let\makelistofdefinitions\makeglossaryofterms

% Old List of Symbols environment and symbol-definition macros
\newenvironment{symbolslist}{%
  \def\njit@listbm{List of Symbols}\njit@listheading{\symheadingname}{\vskip 10pt}{}%
  \begin{singlespace}
}{%
  \end{singlespace}
  \njit@endcontinued
}
\ifdefined\opensymdef\else
  \newcommand{\opensymdef}{}
  \newcommand{\closesymdef}{}
  \newcommand{\newsym}[3][]{\expandafter\gdef\csname #2\endcsname{#3}}
\fi

% Index (with makeidx): listed in the TOC, plain page style
\renewenvironment{theindex}{%
  \clearpage
  \if@twocolumn \@restonecolfalse \else \@restonecoltrue \fi
  \columnseprule \z@
  \columnsep 35\p@
  \twocolumn[\@makeschapterhead{\indexname}\vskip 20pt]%
  \addcontentsline{toc}{chapter}{\indexname}%
  \singlespacing
  \thispagestyle{plain}\parindent\z@
  \parskip\z@ \@plus .3\p@\relax
  \let\item\@idxitem
}{%
  \if@restonecol\onecolumn\else\clearpage\fi
}

% =============================================================
% 13. Problem report
% =============================================================
% Students often compile, see a PDF, and never read the log. So the class
% collects the problems of each run and prints them on a PROBLEM REPORT
% page in front of the abstract on the next run. With no problems there is
% no page. The class option "final" leaves the page out (and the black
% bars of section 1); the problems are still listed in the log.
%
% What goes on the report:
%  * every LaTeX, package, and class error and warning (the class wraps
%    \GenericError and \GenericWarning, which all of them go through);
%  * the class's own checks below: LaTeX commands redefined in the
%    preamble, a citation style that is not in the packages.tex table, a
%    quotation opened with " and never closed;
%  * a scan of the student's own .tex files, at the end of the run, for
%    habits the guide asks students to avoid (\noindent, \vspace,
%    eqnarray, $$, \bf, \def, citations and cross-references typed by
%    hand, ...). A line that ends with the comment %NOCHECK is skipped.
% What cannot go on it: TeX's own low-level errors ("Undefined control
% sequence", "Missing $ inserted", ...), which bypass LaTeX's error
% commands, and overfull lines (they get black bars; see section 1).
%
% Each problem is one line "type|page|file|line|message" in the file
% \jobname.problems: type E (error), W (warning), or S (source scan). The
% file is read at the start of the next run, so the report shows the
% previous run; latexmk and Overleaf run LaTeX several times, so it is up
% to date when they finish.

\newif\ifnjit@probskip
\newif\ifnjit@indoc % page numbers mean something only after \begin{document}
\AddToHook{begindocument/end}{\global\njit@indoctrue}
\newwrite\njit@prob@out
\def\njit@prob@file{\jobname.problems}

% Record one problem: #1 = E or W, #2 = the message. The message is
% expanded the way \GenericWarning expands it for the log.
\def\njit@prob@record#1#2{%
  \ifnjit@probskip\else
    \begingroup
      \def\MessageBreak{ }%
      \set@display@protect
      \edef\njit@prob@line{#1|\ifnjit@indoc\thepage\fi|%
        \ifdefined\CurrentFile\CurrentFile\fi|\the\inputlineno|#2\on@line\@empty\@empty}%
      \njit@prob@write
    \endgroup
  \fi}

\ExplSyntaxOn
% ---- Reading the previous run's problems -------------------------------
\ior_new:N \g__njit_prob_ior
\seq_new:N \g__njit_prob_keys_seq     % one key per distinct problem, in order
\prop_new:N \g__njit_prob_where_prop  % key -> places, separated by ";"
\prop_new:N \g__njit_prob_count_prop  % key -> number of times
\seq_new:N \l__njit_prob_parts_seq
\tl_new:N \l__njit_prob_type_tl
\tl_new:N \l__njit_prob_key_tl
\tl_new:N \l__njit_prob_place_tl
\tl_new:N \l__njit_prob_msg_tl
\tl_new:N \l__njit_prob_tmp_tl

% Messages that only ask for another run are not problems
\regex_const:Nn \c__njit_prob_skip_regex
  { (?i) rerun | there\ were | may\ have\ changed | please\ \(?re\)?run
         | empty\ bibliography
         % LaTeX's tagging code and biblatex warn about their own internals,
         % which a student cannot change
         | has\ no\ related\ structure | structure\ with\ number
         | patching\ footnotes\ failed }
% The line number is part of the place, not of the message
\regex_const:Nn \c__njit_prob_online_regex { \s*on\ input\ line\ \d+\.? }
\regex_const:Nn \c__njit_prob_line_regex
  { \A([EWS])\|([^|]*)\|([^|]*)\|([^|]*)\|(.*)\Z }

% Messages that only ask for another run, or that change from run to run
% while LaTeX settles, are not written: the file must stop changing when
% the document does, or latexmk keeps compiling.
\str_new:N \l__njit_prob_line_str
\cs_new_protected:cpn { njit@prob@write }
  {
    \str_set:NV \l__njit_prob_line_str \njit@prob@line
    \tl_replace_all:Nxn \l__njit_prob_line_str { \iow_newline: } { ~ }
    \regex_match:NVF \c__njit_prob_skip_regex \l__njit_prob_line_str
      { \iow_now:NV \njit@prob@out \l__njit_prob_line_str }
  }
\cs_generate_variant:Nn \iow_now:Nn { NV }
\str_new:N \l__njit_prob_raw_str
\prop_new:N \g__njit_lint_oldts_prop    % file -> time stamp of its last scan
\cs_new_protected:Npn \__njit_prob_read_line:n #1
  {
    \str_set:Nn \l__njit_prob_raw_str {#1}
    \str_if_in:nnT {#1} { | }
      { \__njit_prob_parse:w #1 | | | | \q_stop }
  }
% type|page|file|line|message (the message may itself contain |)
\cs_new_protected:Npn \__njit_prob_parse:w #1 | #2 | #3 | #4 | #5 \q_stop
  {
    \seq_clear:N \l__njit_prob_parts_seq
    \seq_put_right:Nn \l__njit_prob_parts_seq { }
    \seq_put_right:Nn \l__njit_prob_parts_seq {#1}
    \seq_put_right:Nn \l__njit_prob_parts_seq {#2}
    \seq_put_right:Nn \l__njit_prob_parts_seq {#3}
    \seq_put_right:Nn \l__njit_prob_parts_seq {#4}
    \tl_set:Nn \l__njit_prob_type_tl {#1}
    % T lines remember when each file was scanned; S lines are kept so an
    % unchanged file need not be scanned again (see the source scan)
    \str_if_eq:nnT {#1} { T } { \prop_gput:Nnn \g__njit_lint_oldts_prop {#3} {#4} }
    \str_if_eq:nnT {#1} { S }
      {
        \seq_if_exist:cF { g__njit_lint_old_ #3 _seq }
          { \seq_new:c { g__njit_lint_old_ #3 _seq } }
        \seq_gput_right:cV { g__njit_lint_old_ #3 _seq } \l__njit_prob_raw_str
      }
    \__njit_prob_trim:w #5 | | | | \q_stop
  }
\cs_generate_variant:Nn \seq_gput_right:Nn { cV }
% Drop the "| | | |" added above to the message
\cs_new_protected:Npn \__njit_prob_trim:w #1 | | | | #2 \q_stop
  {
    \tl_set:Nn \l__njit_prob_msg_tl {#1}
    \str_if_in:NnT \l__njit_prob_msg_tl { on~input~line }
      { \regex_replace_all:NnN \c__njit_prob_online_regex { } \l__njit_prob_msg_tl }
    \bool_lazy_any:nT
      {
        { \str_if_eq_p:Vn \l__njit_prob_type_tl { E } }
        { \str_if_eq_p:Vn \l__njit_prob_type_tl { W } }
        { \str_if_eq_p:Vn \l__njit_prob_type_tl { S } }
      }
      { \__njit_prob_add: }
  }
\cs_new_protected:Npn \__njit_prob_add:
  {
    \tl_set:Nx \l__njit_prob_key_tl
      { \l__njit_prob_type_tl | \l__njit_prob_msg_tl }
    % The place: "chapter3.tex:40" for the source scan (printed as
    % "chapter3.tex line 40"),
    % "p. 12 (chapter3.tex, line 40)" otherwise
    \tl_set:Nx \l__njit_prob_place_tl
      {
        \str_if_eq:VnTF \l__njit_prob_type_tl { S }
          {
            \seq_item:Nn \l__njit_prob_parts_seq { 4 } :
            \seq_item:Nn \l__njit_prob_parts_seq { 5 }
          }
          {
            \tl_if_blank:eTF { \seq_item:Nn \l__njit_prob_parts_seq { 3 } }
              {
                \bool_lazy_or:nnF
                  { \tl_if_blank_p:e { \seq_item:Nn \l__njit_prob_parts_seq { 4 } } }
                  { \int_compare_p:nNn { 0 \seq_item:Nn \l__njit_prob_parts_seq { 5 } } = { 0 } }
                  {
                    \seq_item:Nn \l__njit_prob_parts_seq { 4 } ,
                    \c_space_tl line~ \seq_item:Nn \l__njit_prob_parts_seq { 5 }
                  }
              }
              {
                p.~\seq_item:Nn \l__njit_prob_parts_seq { 3 }
                \bool_lazy_or:nnF
                  { \tl_if_blank_p:e { \seq_item:Nn \l__njit_prob_parts_seq { 4 } } }
                  { \int_compare_p:nNn { 0 \seq_item:Nn \l__njit_prob_parts_seq { 5 } } = { 0 } }
                  {
                    \c_space_tl ( \seq_item:Nn \l__njit_prob_parts_seq { 4 } ,
                    \c_space_tl line~ \seq_item:Nn \l__njit_prob_parts_seq { 5 } )
                  }
              }
          }
      }
    \prop_get:NVNTF \g__njit_prob_count_prop \l__njit_prob_key_tl \l__njit_prob_tmp_tl
      {
        \prop_gput:NVx \g__njit_prob_count_prop \l__njit_prob_key_tl
          { \int_eval:n { \l__njit_prob_tmp_tl + 1 } }
        \prop_get:NVN \g__njit_prob_where_prop \l__njit_prob_key_tl \l__njit_prob_tmp_tl
        \prop_gput:NVx \g__njit_prob_where_prop \l__njit_prob_key_tl
          { \exp_not:V \l__njit_prob_tmp_tl ; \exp_not:V \l__njit_prob_place_tl }
      }
      {
        \seq_gput_right:NV \g__njit_prob_keys_seq \l__njit_prob_key_tl
        \prop_gput:NVn \g__njit_prob_count_prop \l__njit_prob_key_tl { 1 }
        \prop_gput:NVV \g__njit_prob_where_prop \l__njit_prob_key_tl \l__njit_prob_place_tl
      }
  }
\cs_generate_variant:Nn \regex_match:NnF { NV }
\cs_generate_variant:Nn \str_if_eq_p:nn { Vn }
\cs_generate_variant:Nn \tl_if_blank:nTF { e }
\cs_generate_variant:Nn \tl_if_blank_p:n { e }
\cs_generate_variant:Nn \prop_gput:Nnn { NVx }

\ior_open:NnT \g__njit_prob_ior { \njit@prob@file }
  {
    \ior_str_map_inline:Nn \g__njit_prob_ior { \__njit_prob_read_line:n {#1} }
    \ior_close:N \g__njit_prob_ior
  }
\ExplSyntaxOff

% Start this run's file (after reading the previous one)
\immediate\openout\njit@prob@out=\njit@prob@file\relax

% Every error and warning also goes to the problem file
\expandafter\let\expandafter\njit@GenericWarning
  \csname GenericWarning\space\endcsname
\expandafter\def\csname GenericWarning\space\endcsname#1#2{%
  \njit@prob@record{W}{#2}\njit@GenericWarning{#1}{#2}}
\expandafter\let\expandafter\njit@GenericError
  \csname GenericError\space\endcsname
\expandafter\def\csname GenericError\space\endcsname#1#2#3#4{%
  \njit@prob@record{E}{#2}\njit@GenericError{#1}{#2}{#3}{#4}}

% Messages of LaTeX3 packages (siunitx, tagpdf, and LaTeX's own newer
% code) do not go through \GenericWarning and \GenericError; the class
% wraps the code of the warning and error message classes too.
\ExplSyntaxOn
\cs_new_protected:Npn \__njit_prob_lthree_record:nnnnnnn #1#2#3#4#5#6#7
  {
    \legacy_if:nF { njit@probskip }
      {
        \group_begin:
          \int_set:Nn \tex_newlinechar:D { -1 }
          \int_set:Nn \l_iow_line_count_int { 100000 }
          \tl_set:Nn \l__njit_prob_type_tl {#1}
          \iow_wrap:nnnN
            {
              Package ~ \msg_module_name:n {#2} ~
              \str_if_eq:nnTF {#1} { E } { Error } { Warning } : ~
              \use:c { \c__msg_text_prefix_tl #2 / #3 } {#4} {#5} {#6} {#7}
            }
            { } { } \__njit_prob_lthree_write:n
        \group_end:
      }
  }
\tl_new:N \l__njit_prob_lthree_tl
\cs_new_protected:Npn \__njit_prob_lthree_write:n #1
  {
    \cs_set_eq:NN \protect \exp_not:N
    % One line per problem: the message's line breaks become spaces
    \tl_set:Nn \l__njit_prob_lthree_tl {#1}
    \tl_replace_all:Nxn \l__njit_prob_lthree_tl { \iow_newline: } { ~ }
    \tl_set:Nx \njit@prob@line
      {
        \l__njit_prob_type_tl |
        \legacy_if:nT { njit@indoc } { \thepage } |
        \cs_if_exist:NT \CurrentFile { \CurrentFile } |
        \int_use:N \tex_inputlineno:D |
        \exp_not:V \l__njit_prob_lthree_tl
      }
    \njit@prob@write
  }
\bool_lazy_and:nnT
  { \cs_if_exist_p:N \__msg_warning_code:nnnnnn }
  { \cs_if_exist_p:N \c__msg_text_prefix_tl }
  {
    \cs_new_eq:NN \__njit_msg_warning_code:nnnnnn \__msg_warning_code:nnnnnn
    \cs_gset_protected:Npn \__msg_warning_code:nnnnnn #1#2#3#4#5#6
      {
        \__njit_prob_lthree_record:nnnnnnn { W } {#1} {#2} {#3} {#4} {#5} {#6}
        \__njit_msg_warning_code:nnnnnn {#1} {#2} {#3} {#4} {#5} {#6}
      }
    \cs_new_eq:NN \__njit_msg_error_code:nnnnnn \__msg_error_code:nnnnnn
    \cs_gset_protected:Npn \__msg_error_code:nnnnnn #1#2#3#4#5#6
      {
        \__njit_prob_lthree_record:nnnnnnn { E } {#1} {#2} {#3} {#4} {#5} {#6}
        \__njit_msg_error_code:nnnnnn {#1} {#2} {#3} {#4} {#5} {#6}
      }
  }
\ExplSyntaxOff

% ---- Checks of the preamble ---------------------------------------------
% LaTeX commands that students' old macro files often overwrite with \def:
% \i is the dotless i in \"{\i}, \b \c \d \H \k \r \t \u \v are accents,
% \l \L \o \O \ss \ae \AE \oe \OE are letters. Font encodings
% redefine them too, but always as encoding-dependent commands, whose
% meaning contains "-cmd"; a student's macro does not. They are checked at
% \begin{document}.
\def\njit@textcmds{i,j,b,c,d,H,k,r,t,u,v,l,L,o,O,ss,ae,AE,oe,OE}
\def\njit@savedcmds{}
\def\njit@redefwarning#1{%
  \ClassWarningNoLine{njit_thesis}{%
    Your preamble redefines \expandafter\string\csname#1\endcsname,
    which LaTeX\MessageBreak or a template package uses. Give your
    macro another name, and define it with \string\newcommand,
    which stops with an error instead of silently replacing a
    command}}
\ExplSyntaxOn
\AddToHook { begindocument/before }
  {
    \clist_map_inline:Nn \njit@textcmds
      {
        \exp_args:Ne \str_if_in:nnF { \exp_args:Nc \token_to_meaning:N {#1} } { -cmd }
          { \njit@redefwarning {#1} }
      }
  }
\ExplSyntaxOff
% Package commands, saved when the package is loaded
\def\njit@savepkgcmds#1{%
  \@for\njit@tmp:=#1\do{%
    \expandafter\let\csname njit@saved@\njit@tmp\expandafter\endcsname
      \csname\njit@tmp\endcsname}%
  \edef\njit@savedcmds{\njit@savedcmds#1,}}
\AddToHook{package/amsthm/after}{\njit@savepkgcmds{qed,qedsymbol}}
\AddToHook{package/siunitx/after}{\njit@savepkgcmds{si,SI,num,qty,unit}}
\AddToHook{package/biblatex/after}{\njit@savepkgcmds{cite,textcite,parencite}}
\AddToHook{package/cleveref/after}{\njit@savepkgcmds{cref,Cref}}
\AddToHook{begindocument/before}{%
  \@for\njit@tmp:=\njit@savedcmds\do{%
    \ifx\njit@tmp\@empty\else
      \expandafter\ifx\csname njit@saved@\njit@tmp\expandafter\endcsname
                      \csname\njit@tmp\endcsname
      \else \njit@redefwarning\njit@tmp \fi
    \fi}}

% The citation style must be one of the styles in the packages.tex table.
% Style files from older templates or from the web (such as an ama.bbx)
% format references in ways the GSO does not accept.
\def\njit@okstyles{njit-acm,chem-acs,njit-aip,njit-ama,alphabetic,numeric,%
  apa,njit-asce,njit-harvard,ieee,njit-trb,njit-vancouver,%
  chicago-authordate,chicago-authordate-trad}
\AddToHook{begindocument/before}{%
  \ifdefined\blx@bbxfile
    \@tempswafalse
    \@for\njit@tmp:=\njit@okstyles\do{%
      \ifx\njit@tmp\blx@bbxfile\@tempswatrue\fi}%
    \if@tempswa\else
      \ClassWarningNoLine{njit_thesis}{%
        The citation style `\blx@bbxfile' is not one of the styles in
        the\MessageBreak table in packages.tex. Choose one from that
        table (Table 5.1 of the guide)\MessageBreak and delete any old
        .bbx and .cbx files that are not part of the template}%
    \fi
  \fi}

% A quotation typed with a straight double quote " (csquotes,
% \MakeOuterQuote in packages.tex) that is never closed makes csquotes
% stop at \end{document} with "Unbalanced groups or invalid nesting",
% which does not say where. The class remembers where each outer
% quotation started and says so.
\AddToHook{package/csquotes/after}{%
  \let\njit@csq@bqgroup\csq@bqgroup
  \protected\def\csq@bqgroup{%
    \ifnum\csq@qlevel=\z@
      \xdef\njit@csq@where{page \thepage\space
        (\ifdefined\CurrentFile\CurrentFile, \fi line \the\inputlineno)}%
    \fi
    \njit@csq@bqgroup}%
  \AtEndDocument{%
    \ifnum\csq@qlevel>\z@
      \ClassWarningNoLine{njit_thesis}{%
        The quotation that starts with " on \njit@csq@where\MessageBreak
        is never closed: a quotation opened with ``\space was probably
        closed\MessageBreak with " instead of ''. Everything after it is
        treated as quoted text}%
    \fi}}

% algorithm2e and the algorithm package (loaded in packages.tex) both
% define an algorithm environment. A student who loads algorithm2e gets
% its environment: the algorithm package's definitions are removed first.
\AddToHook{package/algorithm2e/before}{%
  \let\algorithm\@undefined \let\endalgorithm\@undefined
  \expandafter\let\csname algorithm*\endcsname\@undefined
  \expandafter\let\csname endalgorithm*\endcsname\@undefined
  \let\listofalgorithms\@undefined
  \ClassInfo{njit_thesis}{algorithm2e loaded: the algorithm package's
    environment is replaced by algorithm2e's}}
\AddToHook{package/algorithm2e/after}{%
  \AtBeginDocument{\@ifundefined{l@algocf}{}{\let\l@algocf\l@figure}}}

% [h] alone ("here, and nowhere else") often leaves a float stranded at
% the end of a chapter; LaTeX changes it to [ht] with a warning. The class
% quietly uses [htbp] instead, and [h!] becomes [!htbp].
\def\njit@patchxfloat{%
  \let\njit@xfloat\@xfloat
  \def\@xfloat##1[##2]{%
    \def\njit@tmp{##2}%
    \ifx\njit@tmp\njit@fps@h \njit@xfloat{##1}[htbp]%
    \else\ifx\njit@tmp\njit@fps@hx \njit@xfloat{##1}[!htbp]%
    \else\ifx\njit@tmp\njit@fps@xh \njit@xfloat{##1}[!htbp]%
    \else \njit@xfloat{##1}[##2]\fi\fi\fi}}
\AtBeginDocument{\njit@patchxfloat}
\def\njit@fps@h{h}\def\njit@fps@hx{h!}\def\njit@fps@xh{!h}

% ---- Scan of the student's .tex files ------------------------------------
\ExplSyntaxOn
\seq_new:N \g__njit_lint_files_seq
\ior_new:N \g__njit_lint_ior
\int_new:N \l__njit_lint_line_int
\bool_new:N \l__njit_lint_verb_bool
\str_new:N \l__njit_lint_str
\str_new:N \l__njit_lint_test_str
% "Theorem 1.1 of Smith (1990)" is another paper's numbering, not a
% cross-reference
\regex_const:Nn \c__njit_lint_otherref_regex
  { [A-Z][a-z]+ s? (?: ~ | \s )+ \(? [A-Z]? \d+ (?: \. \d+ )* \)? \s+ (?: of | in ) \s }
\tl_new:N \l__njit_lint_file_tl

% Every .tex file read from the document's folder (not from the TeX
% installation) is scanned
\cs_new_protected:Npn \__njit_lint_addfile:n #1
  {
    \str_if_eq:eeT { \str_range:nnn {#1} { -4 } { -1 } } { .tex }
      {
        \file_if_exist:nT { ./#1 }
          { \seq_if_in:NnF \g__njit_lint_files_seq {#1}
              { \seq_gput_right:Nn \g__njit_lint_files_seq {#1} } }
      }
  }
\cs_generate_variant:Nn \__njit_lint_addfile:n { V }
\AddToHook { file/before } { \__njit_lint_addfile:V \CurrentFileUsed }
\AddToHook { begindocument/before }
  { \__njit_lint_addfile:n { \c_sys_jobname_str .tex } }

% The checks: name and pattern (the messages are defined after
% \ExplSyntaxOff below, where spaces count)
\seq_new:N \g__njit_lint_checks_seq
% #1 = name, #2 = strings, one of which a line must contain before the
% (slow) pattern is tried, #3 = pattern
\cs_new_protected:Npn \__njit_lint_check:nnn #1#2#3
  {
    \exp_args:Nc \regex_const:Nn { c__njit_lint_#1_regex } {#3}
    \clist_const:cx { c__njit_lint_#1_clist } {#2}
    \seq_gput_right:Nn \g__njit_lint_checks_seq {#1}
  }
\cs_set_eq:NN \__njit_bs: \c_backslash_str
\__njit_lint_check:nnn { noindent } { \__njit_bs: noindent }
  { \\noindent (?: [^A-Za-z] | \Z ) }
\__njit_lint_check:nnn { vspace } { skip, space }
  { \\(?: vspace | vskip | bigskip | medskip | smallskip | addvspace ) (?: [^A-Za-z] | \Z ) }
\__njit_lint_check:nnn { newpage } { page }
  { \\(?: newpage | clearpage | pagebreak | cleardoublepage ) (?: [^A-Za-z] | \Z ) }
\__njit_lint_check:nnn { eqnarray } { eqnarray }
  { eqnarray }
\__njit_lint_check:nnn { oldfont } { \__njit_bs: bf, \__njit_bs: it, \__njit_bs: rm, \__njit_bs: sl, \__njit_bs: sc, \__njit_bs: sf, \__njit_bs: tt, \__njit_bs: cal }
  { \\(?: bf | it | rm | sl | sc | sf | tt | cal ) (?: [^A-Za-z] | \Z ) }
\__njit_lint_check:nnn { def } { def }
  { \\[gex]?def \s* \\ }
\__njit_lint_check:nnn { counters } { \__njit_bs: setcounter, \__njit_bs: renewcommand }
  { \\(?: renewcommand \*? \s* \{? \s* \\the (?: equation | section | subsection | subsubsection | chapter | figure | table | theorem )
      | setcounter \s* \{ (?: equation | section | subsection | chapter | figure | table | page ) \} ) }
\__njit_lint_check:nnn { citeauthor } { \__njit_bs: citeauthor }
  { \\citeauthor \*? \s* \{ [^\}]* \} (?: ' s )? \s* [(,]? \s* (?: \\citeyear | \(? \d{4} ) }
\__njit_lint_check:nnn { typedcite } { 16, 17, 18, 19, 20 }
  { [A-Z][a-z]+ (?: \s+ et \s+ al\.? )? (?: \s+ \( | , \s+ ) (?: 1[6-9] | 20 ) \d\d [a-z]? \) }
\__njit_lint_check:nnn { hardref } { Section, Chapter, Theorem, Lemma, Proposition, Corollary, Definition, Figure, Table, Equation, Appendix, Algorithm, Remark, Example }
  { (?: Section | Chapter | Theorem | Lemma | Proposition | Corollary | Definition | Figure | Table | Equation | Appendix | Algorithm | Remark | Example ) s? (?: ~ | \s )+ \(? [A-Z]? \d+ (?: \. \d+ )* }
\__njit_lint_check:nnn { quotes } { `` }
  { `` [^'"]* " }

% Comments, \verb text, and verbatim environments are not scanned
\regex_const:Nn \c__njit_lint_comment_regex { (\A | [^\\]) \% .* }
\regex_const:Nn \c__njit_lint_verb_regex
  { \\(?: verb | lstinline ) \*? (?: \+ [^+]* \+ | \| [^|]* \| | ! [^!]* !
      | = [^=]* = | / [^/]* / | @ [^@]* @ | " [^"]* " | : [^:]* : | \{ [^\}]* \} ) }
\regex_const:Nn \c__njit_lint_beginverb_regex
  { \\begin \s* \{ (?: verbatim | Verbatim | lstlisting | minted | comment | filecontents ) \*? \} }
\regex_const:Nn \c__njit_lint_endverb_regex
  { \\end \s* \{ (?: verbatim | Verbatim | lstlisting | minted | comment | filecontents ) \*? \} }
\regex_const:Nn \c__njit_lint_ignore_regex { \% \s* NOCHECK \s* \Z }

% A file that has not changed since the last run (same time stamp, same
% class version) is not scanned again: its findings are copied from the
% previous run's list.
\tl_new:N \l__njit_lint_stamp_tl
\tl_new:N \l__njit_lint_oldstamp_tl
\int_new:N \g__njit_lint_found_int
\cs_new_protected:Npn \__njit_lint_cached:n #1
  {
    \cs_if_exist:NTF \file_timestamp:n
      { \tl_set:Nx \l__njit_lint_stamp_tl { \file_timestamp:n { ./#1 } - \njit@version } }
      { \tl_clear:N \l__njit_lint_stamp_tl }
    \iow_now:Nx \njit@prob@out { T || #1 | \l__njit_lint_stamp_tl | }
    \bool_lazy_and:nnTF
      { ! \tl_if_empty_p:N \l__njit_lint_stamp_tl }
      { \prop_if_in_p:Nn \g__njit_lint_oldts_prop {#1} }
      {
        \prop_get:NnN \g__njit_lint_oldts_prop {#1} \l__njit_lint_oldstamp_tl
        \str_if_eq:VVTF \l__njit_lint_stamp_tl \l__njit_lint_oldstamp_tl
          {
            \seq_if_exist:cT { g__njit_lint_old_ #1 _seq }
              {
                \seq_map_inline:cn { g__njit_lint_old_ #1 _seq }
                  {
                    \iow_now:Nn \njit@prob@out {##1}
                    \int_gincr:N \g__njit_lint_found_int
                  }
              }
          }
          { \__njit_lint_file:n {#1} }
      }
      { \__njit_lint_file:n {#1} }
  }
\cs_new_protected:Npn \__njit_lint_file:n #1
  {
    \int_zero:N \l__njit_lint_line_int
    \bool_set_false:N \l__njit_lint_verb_bool
    \tl_set:Nn \l__njit_lint_file_tl {#1}
    \ior_open:Nn \g__njit_lint_ior { ./#1 }
    \ior_str_map_inline:Nn \g__njit_lint_ior
      {
        \int_incr:N \l__njit_lint_line_int
        \str_set:Nn \l__njit_lint_str {##1}
        \bool_if:NTF \l__njit_lint_verb_bool
          {
            \str_if_in:NnT \l__njit_lint_str { end }
              {
                \regex_match:NVT \c__njit_lint_endverb_regex \l__njit_lint_str
                  { \bool_set_false:N \l__njit_lint_verb_bool }
              }
          }
          {
            \str_if_in:NnTF \l__njit_lint_str { NOCHECK }
              {
                \regex_match:NVTF \c__njit_lint_ignore_regex \l__njit_lint_str
                  { \use_none:n } { \use:n }
              }
              { \use:n }
              {
                \str_if_in:NVT \l__njit_lint_str \c_percent_str
                  { \regex_replace_once:NnN \c__njit_lint_comment_regex { \1 } \l__njit_lint_str }
                \str_if_in:NnT \l__njit_lint_str { verb }
                  { \regex_replace_all:NnN \c__njit_lint_verb_regex { } \l__njit_lint_str }
                \str_if_in:NnT \l__njit_lint_str { lstinline }
                  { \regex_replace_all:NnN \c__njit_lint_verb_regex { } \l__njit_lint_str }
                \__njit_lint_line:
                \str_if_in:NnT \l__njit_lint_str { begin }
                  {
                    \regex_match:NVT \c__njit_lint_beginverb_regex \l__njit_lint_str
                      { \bool_set_true:N \l__njit_lint_verb_bool }
                  }
              }
          }
      }
    \ior_close:N \g__njit_lint_ior
  }
\cs_generate_variant:Nn \regex_match:NnT { NV }
\cs_new_protected:Npn \__njit_lint_line:
  {
    \str_if_empty:NF \l__njit_lint_str
      {
        \seq_map_inline:Nn \g__njit_lint_checks_seq
          {
            \__njit_lint_if_trigger:nT {##1}
              {
                \str_set_eq:NN \l__njit_lint_test_str \l__njit_lint_str
                \str_if_eq:nnT {##1} { hardref }
                  { \regex_replace_all:NnN \c__njit_lint_otherref_regex { } \l__njit_lint_test_str }
                \regex_match:cVT { c__njit_lint_##1_regex } \l__njit_lint_test_str
                  {
                    \iow_now:Nx \njit@prob@out
                      {
                        S || \l__njit_lint_file_tl | \int_use:N \l__njit_lint_line_int |
                        \use:c { njit@lintmsg@##1 }
                      }
                    \int_gincr:N \g__njit_lint_found_int
                  }
              }
          }
      }
  }
\cs_generate_variant:Nn \regex_match:NnT { cV }
\cs_generate_variant:Nn \str_if_in:NnT { NV }
\cs_new_protected:Npn \__njit_lint_if_trigger:nT #1#2
  {
    \clist_map_inline:cn { c__njit_lint_#1_clist }
      {
        \str_if_in:NnT \l__njit_lint_str {##1}
          { \clist_map_break:n {#2} }
      }
  }

\cs_new_protected:Npn \__njit_lint_run:
  {
    \seq_map_function:NN \g__njit_lint_files_seq \__njit_lint_cached:n
    % One summary line in the log (not on the report twice)
    \int_compare:nNnT \g__njit_lint_found_int > 0
      {
        \legacy_if_set_true:n { njit@probskip }
        \ClassWarningNoLine { njit_thesis }
          {
            The~source~check~found~\int_use:N \g__njit_lint_found_int \space
            line(s)~to~fix;~see~the~problem~report
          }
        \legacy_if_set_false:n { njit@probskip }
      }
  }
\AddToHook { enddocument/afterlastpage } { \__njit_lint_run: }
\ExplSyntaxOff

% Messages of the source checks
\def\njit@lintmsg#1#2{\@namedef{njit@lintmsg@#1}{#2}}
\njit@lintmsg{noindent}{\string\noindent: the template indents paragraphs and sets the first line after a heading flush left as the GSO requires. Delete it (Guide, Let the Template Do the Formatting).}
\njit@lintmsg{vspace}{Manual vertical space (\string\vspace, \string\bigskip, ...): the template spaces headings, paragraphs, and floats as the GSO requires. Delete it.}
\njit@lintmsg{newpage}{Manual page break (\string\newpage, \string\clearpage): chapters already start on a new page, and floats find their own place. Delete it.}
\njit@lintmsg{eqnarray}{eqnarray puts too much space around the = sign. Use align (or align*) from amsmath.}
\njit@lintmsg{oldfont}{Old font command (\string\bf, \string\it, \string\rm, \string\cal, ...) from LaTeX 2.09. Use \string\textbf{...}, \string\emph{...}, \string\textrm{...}, \string\mathcal{...}.}
\njit@lintmsg{def}{\string\def\space silently replaces any command of the same name, including LaTeX's own. Use \string\newcommand, which stops with an error if the name is taken.}
\njit@lintmsg{counters}{Manual numbering (\string\setcounter, \string\renewcommand{\string\the...}): the template numbers chapters, appendices, equations, figures, and tables. Delete it.}
\njit@lintmsg{citeauthor}{A citation built from \string\citeauthor\space and a year: use \string\textcite{key} for Author (Year) and \string\cite{key} for (Author, Year) with an author-year style, so the citation style decides the format.}
\njit@lintmsg{typedcite}{Possibly a citation typed by hand, such as Smith (1996): every source must be cited with \string\cite\space or \string\textcite\space and listed in references.bib.}
\njit@lintmsg{hardref}{Possibly a cross-reference typed by hand, such as Section 2.1: if it refers to your thesis, use \string\label\space and \string\cref, so the number is always right.}
\njit@lintmsg{quotes}{A quotation opened with `` and closed with ": close it with '' (two apostrophes).}

% ---- The report page ------------------------------------------------------
% Hints for common messages, printed under the message
\ExplSyntaxOn
\seq_new:N \g__njit_prob_hints_seq
\cs_new_protected:Npn \__njit_prob_hint:nn #1#2
  {
    \seq_gput_right:Nn \g__njit_prob_hints_seq { {#1} {#2} }
  }
\cs_new_protected:Npn \__njit_prob_printhint:n #1
  {
    \seq_map_inline:Nn \g__njit_prob_hints_seq
      {
        \__njit_prob_printhint_aux:nnn {#1} ##1
      }
  }
\cs_new_protected:Npn \__njit_prob_printhint_aux:nnn #1#2#3
  {
    \regex_match:nnT {#2} {#1}
      { \par\nopagebreak\textit{#3} \seq_map_break: }
  }

\seq_new:N \l__njit_prob_places_seq
\int_new:N \l__njit_prob_n_int
\tl_new:N \l__njit_prob_show_tl
% Shorten "Package hyperref Warning: ..." to "hyperref: ..."
\cs_new_protected:Npn \__njit_prob_shorten:N #1
  {
    \regex_replace_once:nnN
      { \A (?: Package | Class ) \s+ (\S+) \s+ (?: Warning | Error ) : \s* }
      { \1 :\  } #1
    \regex_replace_once:nnN
      { \A LaTeX \s+ (?: Font \s+ )? (?: Warning | Error ) : \s* } { } #1
    \regex_replace_once:nnN { \A njit_thesis : \s* } { } #1
  }

% #1 = E, S, or W: print the items of that type
\cs_new_protected:Npn \__njit_prob_section:nn #1#2
  {
    \int_zero:N \l__njit_prob_n_int
    \seq_map_inline:Nn \g__njit_prob_keys_seq
      {
        \str_if_eq:eeT { \str_head:n {##1} } {#1}
          { \int_incr:N \l__njit_prob_n_int }
      }
    \int_compare:nNnT \l__njit_prob_n_int > 0
      {
        \par\addvspace{10pt}
        {\large\bfseries #2~(\int_use:N \l__njit_prob_n_int)\par}
        \nopagebreak\vspace{4pt}
        \seq_map_inline:Nn \g__njit_prob_keys_seq
          {
            \str_if_eq:eeT { \str_head:n {##1} } {#1}
              { \__njit_prob_item:n {##1} }
          }
      }
  }
\cs_new_protected:Npn \__njit_prob_item:n #1
  {
    \tl_set:Nx \l__njit_prob_show_tl { \str_range:nnn {#1} { 3 } { -1 } }
    \__njit_prob_shorten:N \l__njit_prob_show_tl
    \seq_set_split:Nnx \l__njit_prob_places_seq { ; }
      { \prop_item:Nn \g__njit_prob_where_prop {#1} }
    \seq_remove_duplicates:N \l__njit_prob_places_seq
    \seq_remove_all:Nn \l__njit_prob_places_seq { }
    \par\addvspace{6pt}
    \begingroup
    \leftskip=1.5em
    \noindent\llap{\textbullet\hspace{0.7em}}
    \__njit_prob_typeset:V \l__njit_prob_show_tl
    \__njit_prob_printhint:V \l__njit_prob_show_tl
    \int_compare:nNnT { \seq_count:N \l__njit_prob_places_seq } > 0
      {
        \par\nopagebreak
        {
          \color{njit@probgray}
          \int_compare:nNnTF { \prop_item:Nn \g__njit_prob_count_prop {#1} } > 1
            { \prop_item:Nn \g__njit_prob_count_prop {#1} ~ times:~ } { At~ }
          \str_if_eq:eeTF { \str_head:n {#1} } { S }
            { \__njit_prob_fileplaces: }
            { \__njit_prob_places:n { 12 } }
        }
      }
    \par
    \endgroup
  }
% Message text is a string: print ` and ' as themselves, not as curly
% quotes
\cs_new_protected:Npn \__njit_prob_typeset:n #1
  {
    \tl_set:Nn \l__njit_prob_tmp_tl {#1}
    % Command names, with any arguments typed after them in the message
    % (\textbf{...}, \documentclass[final]), and \[ \] \( \), in typewriter type
    \regex_replace_all:nnN
      { \\ ( [A-Za-z]+ \*? | [\[\]()] ) ( (?: \{ [^\}]* \} | \[ [^\]]* \] )* ) }
      { \c{penalty} 0 \c{texttt} \cB\{ \c{textbackslash} \1 \2 \cE\} }
      \l__njit_prob_tmp_tl
    % Names of environments (eqnarray, align*, ...) in typewriter type too
    \regex_replace_all:nnN
      { ( \A | [^A-Za-z\\] )
        ( (?: eqnarray | alignat | align | flalign | equation | gather | multline
            | verbatim | lstlisting | algorithmic | algorithm | itemize
            | enumerate | longtable | tabularx | tabular ) \*? )
        ( [^A-Za-z] | \Z ) }
      { \1 \c{texttt} \cB\{ \2 \cE\} \3 }
      \l__njit_prob_tmp_tl
    \tl_replace_all:Nxn \l__njit_prob_tmp_tl { \c_backslash_str } { \penalty 0 \textbackslash }
    \tl_replace_all:Nxn \l__njit_prob_tmp_tl { ` } { \textasciigrave }
    \tl_replace_all:Nxn \l__njit_prob_tmp_tl { ' } { \textquotesingle }
    \tl_use:N \l__njit_prob_tmp_tl
  }
\cs_generate_variant:Nn \__njit_prob_typeset:n { V }
\cs_generate_variant:Nn \tl_replace_all:Nnn { Nxn }
% Places such as "p. 12 (chapter3.tex, line 40)": at most #1 of them
\cs_new_protected:Npn \__njit_prob_places:n #1
  {
    \int_compare:nNnTF { \seq_count:N \l__njit_prob_places_seq } > {#1}
      {
        \int_step_inline:nn {#1}
          { \seq_item:Nn \l__njit_prob_places_seq {##1} ;~ }
        and~ \int_eval:n { \seq_count:N \l__njit_prob_places_seq - #1 } ~ more
      }
      { \seq_use:Nn \l__njit_prob_places_seq { ;~ } }
  }
% Places "file:line" of the source scan, grouped by file:
% "chapter3.tex lines 8, 12, 13; appendixB.tex line 23"
\tl_new:N \l__njit_prob_file_tl
\clist_new:N \l__njit_prob_lines_clist
\int_new:N \l__njit_prob_nlines_int
\int_new:N \l__njit_prob_shown_int
\cs_new_protected:Npn \__njit_prob_fileplaces:
  {
    \tl_clear:N \l__njit_prob_file_tl
    \int_zero:N \l__njit_prob_shown_int
    \seq_map_inline:Nn \l__njit_prob_places_seq
      {
        \int_compare:nNnTF \l__njit_prob_shown_int < { 30 }
          { \__njit_prob_fileplace:w ##1 \q_stop }
          { \seq_map_break: }
      }
    \__njit_prob_flushfile:
    \int_compare:nNnT { \seq_count:N \l__njit_prob_places_seq } > \l__njit_prob_shown_int
      {
        ;~ and~ \int_eval:n { \seq_count:N \l__njit_prob_places_seq - \l__njit_prob_shown_int } ~ more
      }
  }
\cs_new_protected:Npn \__njit_prob_fileplace:w #1 : #2 \q_stop
  {
    \tl_if_eq:NnF \l__njit_prob_file_tl {#1}
      {
        \__njit_prob_flushfile:
        \tl_set:Nn \l__njit_prob_file_tl {#1}
      }
    \clist_put_right:Nn \l__njit_prob_lines_clist {#2}
    \int_incr:N \l__njit_prob_shown_int
  }
\cs_new_protected:Npn \__njit_prob_flushfile:
  {
    \clist_if_empty:NF \l__njit_prob_lines_clist
      {
        \int_compare:nNnT \l__njit_prob_shown_int > { \clist_count:N \l__njit_prob_lines_clist } { ;~ }
        \tl_use:N \l__njit_prob_file_tl \c_space_tl
        \int_compare:nNnTF { \clist_count:N \l__njit_prob_lines_clist } = 1 { line } { lines }
        \c_space_tl
        \clist_use:Nn \l__njit_prob_lines_clist { ,~ }
        \clist_clear:N \l__njit_prob_lines_clist
      }
  }
\cs_generate_variant:Nn \__njit_prob_printhint:n { V }
\cs_generate_variant:Nn \seq_set_split:Nnn { Nnx }

\cs_new_protected:Npn \njit@problemreport
  {
    \legacy_if:nF { njit@final }
      {
        \seq_if_empty:NF \g__njit_prob_keys_seq
          {
            \clearpage
            \begingroup
            \setcounter{page}{1}
            \gdef\thepage{Report~\arabic{page}}
            \pagestyle{empty}
            \singlespacing \normalfont \small
            \raggedright \parindent=0pt
            \overfullrule=0pt \emergencystretch=3em \sloppy
            {\centering\Large\bfseries\color{njit@probred}
              PROBLEM~REPORT~\par}
            \vspace{6pt}
            {\centering\bfseries
              This~page~is~not~part~of~your~thesis.~It~disappears~when~the~problems~below~are~fixed.\par}
            \vspace{8pt}
            LaTeX~found~these~problems~the~last~time~this~document~was~compiled.~
            Each~is~listed~once,~with~the~places~where~it~happens:~the~PDF~page~
            (p.~12)~and~the~file~and~line,~or~just~the~file~and~line~(chapter3.tex~line~40).~
            The~guide~explains~each~rule.~After~fixing~a~problem,~compile~again;~
            the~report~shows~the~compilation~before~the~last~one,~so~some~problems~take~
            two~runs~to~disappear.\par
            \__njit_prob_section:nn { E } { Errors }
            \__njit_prob_section:nn { S } { Habits~the~guide~asks~you~to~avoid }
            \__njit_prob_section:nn { W } { Warnings }
            \par\addvspace{12pt}
            \textbf{Also~check~the~log.}~Some~errors~cannot~be~listed~here:~
            look~in~the~log~file~(on~Overleaf,~the~Logs~and~output~files~button)~
            for~lines~that~start~with~an~exclamation~mark~(!),~such~as~
            ``Undefined~control~sequence''~or~``Missing~\$~inserted''.~
            Lines~that~run~into~the~right~margin~are~marked~with~a~black~bar.~
            The~class~option~\texttt{final}~(\texttt{\string\documentclass[final]\{njit\textunderscore{}thesis\}})~
            hides~this~report~and~the~bars;~use~it~only~when~nothing~is~left~to~fix.\par
            \clearpage
            \endgroup
          }
      }
  }

% Hints for common messages. \njit@cs{name} prints \name in typewriter type.
\__njit_prob_hint:nn { Token\ not\ allowed\ in\ a\ PDF\ string }
  { Math~or~a~command~in~a~heading:~give~the~PDF~bookmark~plain~text~with~
    \njit@cs{texorpdfstring\{\$M(s)\$\}\{M(s)\}}. }
\__njit_prob_hint:nn { Reference\ .*\ undefined }
  { No~\njit@cs{label}~with~this~name:~check~the~spelling,~or~add~the~\njit@cs{label}. }
\__njit_prob_hint:nn { Citation\ .*\ undefined }
  { This~key~is~not~in~references.bib,~or~Biber~has~not~run~yet. }
\__njit_prob_hint:nn { multiply\ defined }
  { Two~\njit@cs{label}~commands~use~the~same~name;~rename~one~of~them. }
\__njit_prob_hint:nn { already\ defined }
  { A~\njit@cs{newcommand}~or~\njit@cs{newtheorem}~uses~a~name~that~is~already~taken:~choose~another~name. }
\__njit_prob_hint:nn { ended\ by\ \\end\{document\} }
  { An~environment~is~opened~with~\njit@cs{begin}~but~never~closed~with~\njit@cs{end}. }
\__njit_prob_hint:nn { Unbalanced\ groups\ or\ invalid\ nesting }
  { Usually~a~quotation~started~with~"~and~never~closed;~see~the~quotation~item~below. }
\__njit_prob_hint:nn { float\ specifier\ changed }
  { Leave~out~the~placement~option~or~use~[htbp]. }
\ExplSyntaxOff
\def\njit@cs#1{\texttt{\textbackslash#1}}
\definecolor{njit@probred}{rgb}{0.75,0,0}
\definecolor{njit@probgray}{gray}{0.35}

\endinput
