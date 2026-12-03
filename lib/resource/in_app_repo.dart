import 'package:in_app_purchase/in_app_purchase.dart';

class InAppRepo {
  static const String _coffeeId = 'coffee';
  static const Set<String> _productIds = <String>{_coffeeId};

  Stream<List<PurchaseDetails>> get purchaseStream =>
      InAppPurchase.instance.purchaseStream;

  Future<void> purchaseCoffee() async {
    if (!await InAppPurchase.instance.isAvailable()) return;
    final ProductDetailsResponse products = await InAppPurchase.instance
        .queryProductDetails(_productIds);
    if (products.error != null || products.productDetails.isEmpty) return;
    final ProductDetails product = products.productDetails.firstWhere(
      (ProductDetails detail) => detail.id == _coffeeId,
    );
    await InAppPurchase.instance.buyConsumable(
      purchaseParam: PurchaseParam(productDetails: product),
    );
  }

  Future<void> completePurchase(PurchaseDetails purchaseDetails) =>
      InAppPurchase.instance.completePurchase(purchaseDetails);
}
