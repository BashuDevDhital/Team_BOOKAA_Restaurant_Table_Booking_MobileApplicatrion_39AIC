/// Customer data models placeholder for customer profile, preferences, and saved items.
class CustomerProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? avatarUrl;

  const CustomerProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.avatarUrl,
  });
}
