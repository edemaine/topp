"""Exercise the Pandoc filter across pages with one KaTeX process."""

from pathlib import Path
import subprocess
import tempfile


def page(source, *, expect_error=None):
  # Use Markdown so Pandoc passes TeX macro definitions through to KaTeX.
  infile.write_text(source, encoding='utf-8')
  result = subprocess.run(['pandoc', '-d', 'pandoc.defaults', '-f', 'markdown',
                           '-i', infile, '-o', outfile, '-M', 'title=Test'],
                          stdin=renderer.stdout, stdout=renderer.stdin, timeout=20,
                          check=expect_error is None, stderr=subprocess.PIPE if expect_error else None)
  if expect_error:
    assert result.returncode and expect_error in result.stderr, result.stderr
    return
  return outfile.read_text(encoding='utf-8')


css = 'href="katex/katex.min.css"'
with (
  tempfile.TemporaryDirectory(dir='.') as folder,
  subprocess.Popen(['node', 'node_modules/katex/dist/cli.js', '--jsonl'], stdin=subprocess.PIPE,
                   stdout=subprocess.PIPE) as renderer,
):
  # Relative paths work with both Cygwin Python and Windows Pandoc.
  infile = Path(Path(folder).name) / 'input.md'
  outfile = infile.with_name('output.html')
  first = page(r'''$\gdef\sample{123}$ and $\sample$

$$x < y
+ \text{50\%0A}$$''')
  assert first.count('class="katex-html"') == first.count('class="katex-mathml"') == 3
  assert '<mn>123</mn>' in first and '50%0A' in first
  assert 'class="katex-display"' in first and 'x &lt; y' in first
  assert css in first and '<script' not in first
  assert css not in page('No equations here.')
  figure = page('![$92$-piece partition achieving $1.29950$](stainedglass.png)')
  assert 'alt="92-piece partition achieving 1.29950"' in ' '.join(figure.split())
  caption = figure.split('<figcaption')[1].split('</figcaption>')[0]
  assert '<mn>92</mn>' in caption and '<mn>1.29950</mn>' in caption
  inline = page('See ![angle $x$](angle.png) here.')
  assert 'alt="angle x"' in inline and css not in inline
  # Redefining the command with newcommand fails if the first page leaked.
  second = page(r'$\newcommand{\sample}{456}\sample$')
  assert css in second and '<mn>456</mn>' in second
  # A separator in a TeX comment must never start a second worker request.
  for separator, rest in [('\u2028', 'InlineMath 777'), ('\u2029', 'continued')]:
    tex = f'1 %comment{separator}{rest} %E2%80%A8\n+ 2'
    result = page('$$' + tex + '$$ and $3$')
    assert f'<annotation encoding="application/x-tex">{tex}</annotation>' in result
    assert '<mn>2</mn>' in result and '<mn>3</mn>' in result
    assert '<mn>777</mn>' not in result
  # A JSONL error reply must fail the page without killing the worker.
  page(r'$\unknownCommand$', expect_error=b'unknownCommand')
  assert '<mn>789</mn>' in page('$789$')

assert renderer.returncode == 0
