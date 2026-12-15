import assert from 'node:assert/strict';
import { test } from 'node:test';
import { fee } from './fee.mjs';

test('positive orders pay 3', () => {
  assert.equal(fee(10), 3);
});
