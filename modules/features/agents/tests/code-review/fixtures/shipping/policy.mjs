export const freeShippingMinimum = 50;

export function qualifiesForFreeShipping(subtotal) {
  return subtotal >= freeShippingMinimum;
}
