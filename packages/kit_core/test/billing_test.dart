import 'package:kit_core/kit_core.dart';
import 'package:test/test.dart';

void main() {
  const pro = Product(id: 'pro_monthly', title: 'Pro', price: r'$4.99');

  test('apps that sell nothing get an empty, unavailable store', () async {
    const billing = NoBilling();
    expect(await billing.isAvailable(), isFalse);
    expect((await billing.products({'pro_monthly'})).valueOrNull, isEmpty);
  });

  test('a purchase arrives on the stream and can be completed', () async {
    final billing = FakeBilling([pro]);
    addTearDown(billing.dispose);

    final products = (await billing.products({'pro_monthly'})).valueOrNull!;
    final purchase = billing.purchases.first;
    await billing.buy(products.single);

    final bought = await purchase;
    expect(bought.productId, 'pro_monthly');
    await billing.complete(bought);
    expect(billing.completed, ['pro_monthly']);
  });
}
