import 'dart:math';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ReceiptDetailsPage extends StatelessWidget {
  const ReceiptDetailsPage({super.key});

  String _formatTimestamp(String timestamp) {
    try {
      final dt = DateTime.fromMillisecondsSinceEpoch(int.parse(timestamp));
      return '${dt.day}/${dt.month}/${dt.year} à ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Date invalide';
    }
  }

  // Générer des données de reçu fictives basées sur le QR code
  Map<String, dynamic> _generateReceiptData() {
    final random = Random('qrCode'.hashCode);

    // Générer des articles aléatoires
    final items = [
      {'name': 'Café Expresso', 'price': 3.50},
      {'name': 'Croissant', 'price': 2.80},
      {'name': 'Pain au chocolat', 'price': 2.90},
      {'name': 'Sandwich jambon-beurre', 'price': 5.50},
      {'name': 'Jus d\'orange', 'price': 3.20},
      {'name': 'Eau minérale', 'price': 2.00},
      {'name': 'Salade César', 'price': 8.90},
      {'name': 'Quiche Lorraine', 'price': 6.50},
    ];

    final numItems = 2 + random.nextInt(4); // 2 à 5 articles
    final selectedItems = <Map<String, dynamic>>[];

    for (int i = 0; i < numItems; i++) {
      final item = items[random.nextInt(items.length)];
      final quantity = 1 + random.nextInt(2);
      selectedItems.add({
        'name': item['name'],
        'price': item['price'],
        'quantity': quantity,
      });
    }

    // Calculer le total
    double subtotal = 0;
    for (var item in selectedItems) {
      subtotal += (item['price'] as double) * (item['quantity'] as int);
    }

    final tax = subtotal * 0.20; // TVA 20%
    final total = subtotal + tax;

    return {
      'items': selectedItems,
      'subtotal': subtotal,
      'tax': tax,
      'total': total,
      'receiptNumber':
          'REC-${random.nextInt(99999).toString().padLeft(5, '0')}',
      'storeName': 'Café du Commerce',
      'storeAddress': '123 Rue de la Paix, 75001 Paris',
      'paymentMethod': random.nextBool() ? 'Carte bancaire' : 'Espèces',
    };
  }

  @override
  Widget build(BuildContext context) {
    final receiptData = _generateReceiptData();
    final timestamp = '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du Reçu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Logique de partage ici
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fonctionnalité de partage à venir'),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // En-tête avec statut validé
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade600, Colors.green.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 64,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Reçu Validé',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'N° ${receiptData['receiptNumber']}',
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ],
              ),
            ),

            // Corps du reçu
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Informations du magasin
                  Center(
                    child: Column(
                      children: [
                        Text(
                          receiptData['storeName'],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          receiptData['storeAddress'],
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Date et heure
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Date & Heure:',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        timestamp.isNotEmpty
                            ? _formatTimestamp(timestamp)
                            : DateTime.now().toString().substring(0, 16),
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Identifiant
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Identifiant:',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        'N/A',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Articles
                  const Text(
                    'Articles',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  ...((receiptData['items'] as List).map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name'],
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  '${item['quantity']}x ${(item['price'] as double).toStringAsFixed(2)}€',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${((item['price'] as double) * (item['quantity'] as int)).toStringAsFixed(2)}€',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList()),

                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Sous-total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Sous-total:'),
                      Text(
                        '${receiptData['subtotal'].toStringAsFixed(2)}€',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // TVA
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'TVA (20%):',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      Text(
                        '${receiptData['tax'].toStringAsFixed(2)}€',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(thickness: 2),
                  const SizedBox(height: 16),

                  // Total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TOTAL:',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${receiptData['total'].toStringAsFixed(2)}€',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Mode de paiement
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Mode de paiement:',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Row(
                        children: [
                          Icon(
                            receiptData['paymentMethod'] == 'Carte bancaire'
                                ? Icons.credit_card
                                : Icons.money,
                            size: 18,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            receiptData['paymentMethod'],
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Message de remerciement
                  Center(
                    child: Column(
                      children: [
                        const Text(
                          'Merci de votre visite !',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'À bientôt',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // QR Code du reçu
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          QrImageView(
                            data: 'qrCode',
                            version: QrVersions.auto,
                            size: 120.0,
                            backgroundColor: Colors.white,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Code de vérification',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Boutons d'action
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Logique pour télécharger/sauvegarder
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Reçu sauvegardé avec succès'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      icon: const Icon(Icons.download),
                      label: const Text('Télécharger le reçu'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      icon: const Icon(Icons.home),
                      label: const Text('Retour à l\'accueil'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
