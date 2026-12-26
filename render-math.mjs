import { cpSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { createInterface } from 'node:readline'
import { fileURLToPath } from 'node:url'
import katex from 'katex'

const dist = dirname(fileURLToPath(import.meta.resolve('katex/dist/katex.min.css')))
for (const file of ['katex.min.css', 'fonts']) {
  cpSync(join(dist, file), join('html/katex', file), { recursive: true })
}
cpSync(join(dist, '..', 'LICENSE'), 'html/katex/LICENSE')

// One request per Math node from render-math.lua. Only share macros within a page.
let macros
for await (const line of createInterface({ input: process.stdin, crlfDelay: Infinity })) {
  if (line === 'reset') {
    macros = {}
    continue
  }
  const request = /^(InlineMath|DisplayMath) (.*)$/su.exec(line)
  if (!request || !macros) throw new Error('Unexpected request from Pandoc: ' + line)
  const tex = decodeURIComponent(request[2])
  const html = katex.renderToString(tex, {
    displayMode: request[1] === 'DisplayMath', macros, strict: 'ignore'
  })
  process.stdout.write(html.replaceAll('%', '%25').replaceAll('\n', '%0A').replaceAll('\r', '%0D') + '\n')
}
