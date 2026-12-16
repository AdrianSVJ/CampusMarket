enum AppRoute {
  home('/'),
  catalog('/catalog', requiresSession: true),
  map('/map', requiresSession: true),
  favorites('/favorites', requiresSession: true),
  profile('/profile', requiresSession: true),
  publish('/products/new', requiresSession: true),
  product('/products/:productId', requiresSession: true),
  editProduct('/products/:productId/edit', requiresSession: true),
  productMap('/products/:productId/map', requiresSession: true),
  myProducts('/my-products', requiresSession: true),
  login('/login'),
  register('/register'),
  resetPassword('/reset-password');

  const AppRoute(this.path, {this.requiresSession = false});

  final String path;
  final bool requiresSession;
}
