# In-app purchases

The kit has the **interface** (`Billing`, kit_core) and registers
`NoBilling`, so apps that sell nothing carry no store code. Apps that sell
subscriptions or one-time unlocks add an adapter.

## Why the server must verify

A purchase on the phone can be faked. The safe flow is:

```text
app: buy(product) ──► store payment sheet
store ──► app: Purchase(verificationData)
app ──► your server: POST /v1/billing/verify
server ──► Google Play Developer API / App Store Server API: is it real?
server: record entitlement ──► app: what the user now has
app: complete(purchase)
```

Entitlements (who has "Pro" until when) live on **your server**, which also
receives the stores' server notifications (Play RTDN, App Store Server
Notifications v2) for renewals, refunds and cancellations.

## Adding the adapter

1. Products in Play Console and App Store Connect (same ids on both).
2. `flutter pub add in_app_purchase` in the app.
3. An adapter `InAppPurchaseBilling implements Billing` over
   `InAppPurchase.instance`: `queryProductDetails` → `Product`,
   `buyNonConsumable` / `buyConsumable`, map `purchaseStream` to `Purchase`
   (`verificationData.serverVerificationData`, `verificationData.source`),
   `completePurchase`, `restorePurchases`.
4. Register it instead of `NoBilling` in `injector.dart`, and start listening
   to `purchases` at start-up — a payment can finish while the app is closed.
5. A paywall feature module: products with the store's prices (never
   hard-coded), **Restore purchases** button, links to terms and privacy.

Test the flow with `FakeBilling`; test real payments with Play internal
testing and App Store sandbox accounts.

## Store rules worth knowing

- Digital goods and features **must** use store billing (not a card form).
- Show price, period and renewal terms before the user subscribes.
- iOS requires a **Restore purchases** button.
- Google Play refunds purchases not acknowledged (`complete`) within 3 days.
