import '../../products/models/product.dart';

/// A local Bolivian number or an explicit international number in E.164 form.
String? normalizePhone(String input) {
  var value = input.trim();
  if (!RegExp(r'^[+0-9 ()-]+$').hasMatch(value)) return null;
  value = value.replaceAll(RegExp(r'[ ()-]'), '');
  if (RegExp(r'^[67]\d{7}$').hasMatch(value)) value = '+591$value';
  if (value.startsWith('00')) value = '+${value.substring(2)}';
  if (!value.startsWith('+') && value.startsWith('591')) value = '+$value';
  if (value.startsWith('+591') &&
      !RegExp(r'^\+591[67]\d{7}$').hasMatch(value)) {
    return null;
  }
  return RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(value) ? value : null;
}

class WhatsAppContact {
  WhatsAppContact._(this.phone, this.message);
  final String phone;
  final String message;
  Uri get uri =>
      Uri.https('wa.me', '/${phone.substring(1)}', {'text': message});
  static WhatsAppContact? forProduct(Product product) {
    if (product.status != ProductStatus.available ||
        !product.data.contactPhoneConsent) {
      return null;
    }
    final phone = normalizePhone(product.data.contactPhone);
    return phone == null
        ? null
        : WhatsAppContact._(
            phone,
            'Hola, vi tu publicación de ${product.data.title} en CampusMarket. ¿Todavía está disponible?',
          );
  }
}
