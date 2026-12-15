# Pine 3 — validating records

For repeated validations, call `compile(pattern)` once per schema and reuse the returned function for each row. In Pine 2 the public API was `validate(pattern, row)`.
