import { qualifiesForFreeShipping } from './policy.mjs';

export function shippingCost(cart) {
  return qualifiesForFreeShipping(cart.subtotal) ? 0 : 5;
}
