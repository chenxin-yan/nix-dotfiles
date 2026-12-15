import { test } from 'node:test';
import assert from 'node:assert/strict';
import { showFreeShipping } from './banner.mjs';
import { shippingCost } from './shipping.mjs';

test('the banner matches the shipping charge', () => {
  for (const subtotal of [49, 50, 51]) {
    const cart = { subtotal };
    assert.equal(showFreeShipping(cart), shippingCost(cart) === 0);
  }
});
