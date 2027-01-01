# TOPP: The Open Problems Project

[TOPP.py](TOPP.py) is an [open-source](LICENSE) tool for converting TOPP-style
[problem specification files](Problems) into a website with those problems.
It uses [pandoc](https://pandoc.org/) to convert (limited) LaTeX into HTML,
including [KaTeX](https://katex.org/) for powerful LaTeX math rendering.

In particular, this repository builds
[the official TOPP problem list](https://topp.openproblem.net/)
via [Netlify](https://www.netlify.com/).
To build locally, install Python 3.10 or later, TeX Live, Pandoc 3.1.1 or newer, Node.js 24
and pnpm 10. From the repository root, run `pnpm install --frozen-lockfile`
and then `python3 TOPP.py`. The build renders math as HTML and MathML
and copies KaTeX styles and fonts into `html/katex`. Reading the generated
pages requires no JavaScript.

The build starts one [KaTeX CLI](https://katex.org/docs/cli) process
in JSON Lines mode (`katex --jsonl`).
For each page, Pandoc reads and writes files, so its
[Lua filter](render-math.lua) can use standard input and output to talk
directly to that process. Each formula becomes an HTML inline node before
Pandoc writes the page. Macro definitions are shared within a page and
reset between pages. Run `python3 test-math.py` to test this exchange.

## Submitting Updates

If you'd like to update any of the TOPP problems &mdash; for example,
to indicate progress from a recent paper or to correct a typo &mdash;
then please make a
[Github Pull Request](https://opensource.com/article/19/7/create-pull-request-github).
You probably want to:
1. edit a [problem specification file](Problems), and
2. add an entry to [the BibTeX file](topp.bib).

To correct a typo without adding a bib entry, you can go to the
[problem specification file](Problems) and click Github's Edit button.
This will create a fork with your change, which you can submit as a PR.

In the past, new problem submissions were created using
[this problem template](Problems/problem.template).
Feel free to use this template in your own project.
