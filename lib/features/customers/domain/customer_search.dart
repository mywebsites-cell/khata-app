import 'customer.dart';

List<Customer> filterCustomers(List<Customer> customers, String query) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return customers;

  return customers.where((customer) {
    return customer.name.toLowerCase().contains(normalizedQuery) ||
        customer.phone.toLowerCase().contains(normalizedQuery);
  }).toList();
}
