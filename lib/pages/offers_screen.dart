import 'package:flutter/material.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Partner Hotel Discount', 'Save up to 20% on bookings'),
      ('Supplier Deal', 'Bulk purchase rebates for APHA members'),
      ('Event Pass', 'Early-bird pricing for APHA Summit'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Offers')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final (title, subtitle) = items[i];
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: const Icon(Icons.local_offer_outlined),
              title: Text(title),
              subtitle: Text(subtitle),
              trailing: FilledButton(
                onPressed: () {},
                child: const Text('Claim'),
              ),
            ),
          );
        },
      ),
    );
  }
}
