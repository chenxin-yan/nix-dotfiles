# Panel kit (fictional)

The app uses Panel kit 2.4, supplied in panel-kit.mjs. Several panels can be open at once. Each subscribes to price changes until it closes.

## 2.4 lifecycle guide

Return the cleanup function from setup. The kit calls that function when the corresponding panel closes. A subscription returns its own unsubscribe function.

## 3.0 preview

Setup receives an abort signal. Subscriptions can use it instead of returning a cleanup function. This API is not available in 2.4.
