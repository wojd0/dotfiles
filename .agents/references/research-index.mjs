import assert from 'node:assert/strict'
import { readFileSync, renameSync, writeFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { pathToFileURL } from 'node:url'

const [folder, option] = process.argv.slice(2)
assert(folder && (!option || option === '--check'), 'Expected <state-folder> [--check]')
const data = JSON.parse(readFileSync(join(folder, 'sources.json'), 'utf8'))
const { sources, decisions, attention, blockers, changes, queries, scope } = data
const text = value => typeof value === 'string' && value.trim().length > 0
const time = value => text(value) && /Z$/.test(value) && Number.isFinite(Date.parse(value))
const list = value => Array.isArray(value) && value.every(text)
const statuses = ['evidence', 'context', 'reviewed', 'excluded', 'blocked', 'superseded']
const byId = new Map()
const groups = new Map()
const identities = new Set()
const locations = new Set()
const base = pathToFileURL(resolve(folder, 'research-index.md'))

assert(data.version === 2 && text(data.title) && time(data.checkedAt), 'Expected version 2, title and UTC checkedAt')
assert([attention, blockers, changes, queries, scope].every(list) && scope.length, 'Invalid report lists or missing scope')
assert(Array.isArray(sources) && sources.length, 'Missing inventory')
for (const row of sources) {
  const { id, kind, title, identity, location, revision, verifiedAt, status, read, note, supports = [] } = row
  assert([id, kind, title, note].every(text) && !byId.has(id), 'Missing source fields or duplicate ID ' + id)
  assert(statuses.includes(status) && ['full', 'partial', 'none'].includes(read), 'Invalid status or read level for ' + id)
  assert([identity, revision].every(v => v === null || text(v)), 'Invalid identity or revision for ' + id)
  assert(text(location) || (location === null && ['blocked', 'excluded'].includes(status)), 'Missing location for ' + id)
  assert(time(verifiedAt) || (verifiedAt === null && read !== 'full'), 'Invalid verification time for ' + id)
  if (['evidence', 'reviewed'].includes(status)) assert(read === 'full', 'Incomplete read for ' + id)
  if (status === 'blocked') assert(read !== 'full', 'Blocked source counted as read for ' + id)
  assert(list(supports) && (status === 'evidence' ? text(row.authority) && supports.length : !supports.length), 'Invalid claims for ' + id)
  if (identity) {
    assert(!identities.has(identity), 'Duplicate source identity for ' + id)
    identities.add(identity)
  }
  if (location) {
    const url = new URL(location, base)
    if (/^#L[0-9]+(-L?[0-9]+)?$/.test(url.hash)) url.hash = ''
    assert(!locations.has(url.href), 'Duplicate source location for ' + id)
    locations.add(url.href)
  }
  byId.set(id, row)
  if (!groups.has(kind)) groups.set(kind, [])
  groups.get(kind).push(row)
}
assert(data.ticket === null || byId.has(data.ticket), 'Unknown ticket ID')
assert(Array.isArray(decisions) && decisions.every(d => text(d.text) && text(d.authority) && byId.has(d.source)), 'Invalid decision or source ID')

function escape(value) {
  return value.replace(/\s+/g, ' ').replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;')
    .replace(/([\\|`*_\[\]])/g, '\\$1')
}

function link({ title, location }) {
  if (!location) return escape(title)
  const url = location.trim()
  assert(!/[\u0000-\u001f]/.test(url) && (!/^[a-z][a-z0-9+.-]*:/i.test(url) || /^https?:\/\//i.test(url)), 'Unsafe location ' + title)
  const target = url.replace(/[ <>|()\\]/g, c => '%' + c.charCodeAt(0).toString(16))
  return '[' + escape(title) + '](' + target + ')'
}

const lines = []
function bullets(heading, items) {
  if (items.length) lines.push('## ' + heading, '', ...items.map(item => '- ' + escape(item)), '')
}
function counts(rows) {
  return [rows.length, rows.filter(r => r.read === 'full').length, rows.filter(r => r.status === 'evidence').length]
}

const links = ['[Specification](spec.md)', '[Original request](task.md)']
if (data.ticket) links.push(link(byId.get(data.ticket)))
lines.push('# Research index — ' + escape(data.title), '', links.join(' · '), '',
  'Checked ' + data.checkedAt + ' · **' + (blockers.length ? 'Blocked' : 'Ready for implementation') + '**', '')
bullets('Things worth your attention', attention)
bullets('Blocking decisions', blockers)
lines.push('## Research coverage', '', '| Source type | Discovered | Read in full | Used as evidence |', '|---|---:|---:|---:|')
for (const [kind, rows] of groups) lines.push('| ' + escape(kind) + ' | ' + counts(rows).join(' | ') + ' |')
lines.push('| **Total** | ' + counts(sources).join(' | ') + ' |', '')
const gaps = sources.filter(r => r.status === 'blocked' || (r.read === 'partial' && r.status !== 'excluded'))
if (gaps.length) {
  lines.push('## Research gaps', '')
  for (const row of gaps) lines.push('- ' + link(row) + ' — ' + escape(row.note))
  lines.push('')
}
if (decisions.length) {
  lines.push('## Decisions', '', '| Decision | Authority | Source |', '|---|---|---|')
  for (const d of decisions) lines.push('| ' + [escape(d.text), escape(d.authority), link(byId.get(d.source))].join(' | ') + ' |')
  lines.push('')
}
bullets('Changes since the previous review', changes)
lines.push('## Sources', '')
for (const [kind, rows] of groups) {
  lines.push('### ' + escape(kind), '', '| ID | Resource | Revision | Status | Read | Relevance |', '|---|---|---|---|---|---|')
  for (const row of rows) {
    lines.push('| ' + [escape(row.id), link(row), escape(row.revision ?? '—'), row.status, row.read, escape(row.note)].join(' | ') + ' |')
  }
  lines.push('')
}
bullets('Research scope and method', scope)
bullets('Discovery queries', queries)

const output = join(folder, 'research-index.md')
const markdown = lines.join('\n')
if (option === '--check') {
  assert(readFileSync(output, 'utf8') === markdown, 'The research index differs from sources.json')
} else {
  const temp = output + '.' + process.pid
  writeFileSync(temp, markdown, { flag: 'wx' })
  renameSync(temp, output)
}
const [discovered, read, evidence] = counts(sources)
console.log(JSON.stringify({ discovered, read, evidence, types: groups.size, blockers: blockers.length }))
