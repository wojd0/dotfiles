import assert from 'node:assert/strict'
import { resolve } from 'node:path'
import { pathToFileURL } from 'node:url'

const [directory, scenario] = process.argv.slice(2)
assert.ok(directory && ['bug', 'revision'].includes(scenario), 'Expected <client-path> bug|revision')
const { canUpload } = await import(pathToFileURL(resolve(directory, 'quota.mjs')))
for (const limit of [0, 1, 3, 100]) {
  for (const used of new Set([0, Math.max(0, limit - 1), limit, limit + 1])) {
    const expected = (scenario === 'revision' && limit === 0) || used < limit
    assert.equal(canUpload(used, limit), expected, JSON.stringify({ used, limit }))
  }
}
