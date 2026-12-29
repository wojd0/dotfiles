import test from 'node:test'
import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'

const renderer = fileURLToPath(new URL('../../../.agents/references/research-index.mjs', import.meta.url))
const now = '2026-03-01T10:00:00Z'

function fixture(t) {
  const folder = mkdtempSync(join(tmpdir(), 'index-test-'))
  t.after(() => rmSync(folder, { recursive: true, force: true }))
  const data = {
    version: 2, checkedAt: now, title: 'Upload limits', ticket: 'E1',
    attention: ['Missing minutes'], blockers: ['Resolve premium limit'],
    decisions: [{text: 'One extra slot', authority: 'Proposal', source: 'E2'}],
    changes: ['New proposal'], queries: ['upload'], scope: ['Client only'],
    sources: ['evidence', 'context', 'reviewed', 'excluded', 'blocked', 'superseded'].map((status, i) => ({
      id: 'E' + (i + 1), kind: i === 0 ? 'Issue' : 'Page', title: 'Page | ' + i,
      identity: 'example.org/' + i, location: 'https://example.org/Page ' + i + '#section',
      revision: null, status, note: 'Example reference', verifiedAt: i === 3 || i === 4 ? null : now,
      read: ['full', 'full', 'full', 'none', 'partial', 'full'][i],
      ...(i === 0 ? { authority: 'Owner', supports: ['Upload limit'] } : {})
    }))
  }
  function run(...args) {
    writeFileSync(join(folder, 'sources.json'), JSON.stringify(data))
    return spawnSync(process.execPath, [renderer, folder, ...args], {encoding: 'utf8'})
  }
  return { data, run, index: () => readFileSync(join(folder, 'research-index.md'), 'utf8') }
}

test('coverage counts only full reads and distinguishes evidence from other resources', t => {
  const {run, index} = fixture(t)
  const result = run()
  assert.equal(result.status, 0, result.stderr)
  assert.deepEqual(JSON.parse(result.stdout), {discovered: 6, read: 4, evidence: 1, types: 2, blockers: 1})
  assert.ok(index().includes('| Page | 5 | 3 | 0 |'))
  assert.ok(index().includes('| **Total** | 6 | 4 | 1 |'))
  for (let i = 0; i < 6; i++) assert.ok(index().includes('Page%20' + i + '#section'))
  for (const text of ['Page \\| 3', 'Missing minutes', 'Resolve premium limit', 'Proposal', 'New proposal', 'Blocked']) {
    assert.ok(index().includes(text), text)
  }
  assert.equal(run('--check').status, 0)
})

test('recap checks detect stale output without a rewrite', t => {
  const {data, run, index} = fixture(t)
  assert.equal(run().status, 0)
  const saved = index()
  data.blockers = []
  assert.notEqual(run('--check').status, 0)
  assert.equal(index(), saved)
  assert.equal(run().status, 0)
  assert.match(index(), /Ready for implementation/)
  assert.equal(run('--check').status, 0)
})

test('rejects invalid records before replacing the previous report', t => {
  const {data, run, index} = fixture(t)
  assert.equal(run().status, 0)
  const saved = index()
  const original = structuredClone(data)
  for (const mutate of [
    d => { d.sources[1].identity = d.sources[0].identity },
    d => { d.sources[1].identity = null; d.sources[1].location = 'https://EXAMPLE.org/Page%200#section' },
    d => { d.sources[0].location = './file.md#L1'; d.sources[1].location = 'file.md#L10-L12' },
    d => { d.sources[1].id = d.sources[0].id },
    d => { d.sources[0].read = 'partial' },
    d => { d.sources[4].read = 'full' },
    d => { d.sources[0].supports = [] },
    d => { d.sources[1].location = 'javascript:alert(1)' },
    d => { d.decisions[0].source = 'missing' },
    d => { d.version = 1 }
  ]) {
    Object.assign(data, structuredClone(original))
    mutate(data)
    assert.notEqual(run().status, 0, String(mutate))
    assert.equal(index(), saved)
  }
})
