// Run with: node check.test.js
'use strict';
const assert = require('node:assert/strict');
require('./check.js');
const evaluate = globalThis.checkTask;
const clean = {deposit: false, fee: false, signature: false, secret: false, verified: true};

// Explore the full decision table. Only one set of answers can reach review.
const answers = [true, false, null];
let cases = 0;
for (const secret of answers)
for (const deposit of answers)
for (const fee of answers)
for (const signature of answers)
for (const verified of answers) {
  const input = Object.freeze({secret, deposit, fee, signature, verified});
  const expected = secret === true ? 'stop'
    : deposit === true || fee === true ? 'skip'
    : Object.keys(clean).every(key => clean[key] === input[key]) ? 'review' : 'hold';
  const reasons = Object.keys(input).filter(key => input[key] === !clean[key]);
  if (Object.values(input).includes(null)) reasons.push('unknown');
  assert.deepEqual(evaluate(input), {status: expected, reasons}, JSON.stringify(input));
  cases++;
}
assert.equal(cases, 243);

let edgeCases = 0;
for (const input of [null, undefined, 0, 'yes', [], {}, Object.create(clean)]) {
  assert.deepEqual(evaluate(input), {status: 'hold', reasons: ['unknown']});
  edgeCases++;
}
for (const key of Object.keys(clean)) {
  for (const value of [undefined, 0, 1, 'false', 'true', {}, []]) {
    assert.deepEqual(evaluate({...clean, [key]: value}), {status: 'hold', reasons: ['unknown']});
    edgeCases++;
  }
}
assert.deepEqual(evaluate({secret: true, fee: true}), {
  status: 'stop', reasons: ['secret', 'fee', 'unknown']
});
edgeCases++;
console.log('Passed ' + cases + ' decision combinations and ' + edgeCases + ' edge cases.');
