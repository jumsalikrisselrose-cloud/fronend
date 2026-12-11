
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/app_colors.dart';
import '../../services/sales_service.dart';
import '../../services/product_service.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  List<dynamic> sales = [];
  List<dynamic> products = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // LOAD SALES AND PRODUCTS
  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final results = await Future.wait([
        SalesService.getSales(),
        ProductService.getProducts(),
      ]);

      if (!mounted) return;

      setState(() {
        sales = results[0];
        products = results[1];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load sales: $e'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  // ADD OR EDIT SALE
  void showSaleDialog({Map<String, dynamic>? sale}) {
    final isEditing = sale != null;

    final quantityController = TextEditingController(
      text: sale?['quantity']?.toString() ?? '1',
    );

    final availableProducts = products.where((product) {
      final stock = int.tryParse(product['stock'].toString()) ?? 0;
      return stock > 0;
    }).toList();

    int? selectedProductId;

    if (availableProducts.isNotEmpty) {
      selectedProductId = availableProducts.first['id'] as int;
    }

    bool dialogIsSaving = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContentContext, setDialogState) {
            return AlertDialog(
              title: Text(
                isEditing ? 'Edit Sale' : 'Record New Sale',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isEditing) ...[
                      DropdownButtonFormField<int>(
                        initialValue: selectedProductId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Select Product',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(
                            Icons.inventory_2_outlined,
                          ),
                        ),
                        items: availableProducts.map((product) {
                          final id = product['id'] as int;
                          final name = product['name'].toString();
                          final stock = product['stock'];

                          return DropdownMenuItem<int>(
                            value: id,
                            child: Text(
                              '$name (Stock: $stock)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: dialogIsSaving
                            ? null
                            : (value) {
                                setDialogState(() {
                                  selectedProductId = value;
                                });
                              },
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.shopping_cart_outlined),
                      ),
                    ),
                    if (!isEditing && availableProducts.isEmpty) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'No products with available stock. Add or restock a product first.',
                        style: TextStyle(
                          color: AppColors.red,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: dialogIsSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.burgundy,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: dialogIsSaving ||
                          (!isEditing && availableProducts.isEmpty)
                      ? null
                      : () async {
                          final quantity = int.tryParse(
                            quantityController.text.trim(),
                          );

                          if (quantity == null || quantity <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please enter a valid quantity.',
                                ),
                              ),
                            );
                            return;
                          }

                          if (!isEditing && selectedProductId == null) {
                            return;
                          }

                          setDialogState(() {
                            dialogIsSaving = true;
                          });

                          try {
                            if (isEditing) {
                              await SalesService.updateSale(
                                saleId: sale['id'] as int,
                                quantity: quantity,
                              );
                            } else {
                              await SalesService.addSale(
                                productId: selectedProductId!,
                                quantity: quantity,
                              );
                            }

                            if (!mounted) return;

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }

                            await loadData();

                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEditing
                                      ? 'Sale updated successfully!'
                                      : 'Sale recorded successfully!',
                                ),
                                backgroundColor: AppColors.green,
                              ),
                            );
                          } catch (e) {
                            if (dialogContentContext.mounted) {
                              setDialogState(() {
                                dialogIsSaving = false;
                              });
                            }

                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: $e'),
                                backgroundColor: AppColors.red,
                              ),
                            );
                          }
                        },
                  child: dialogIsSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEditing ? 'Update Sale' : 'Save Sale'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      quantityController.dispose();
    });
  }

  // DELETE SALE
  Future<void> deleteSale(int saleId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Sale'),
          content: const Text(
            'Are you sure you want to delete this sale?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    try {
      await SalesService.deleteSale(saleId);

      if (!mounted) return;

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sale deleted successfully!'),
          backgroundColor: AppColors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete sale: $e'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  // FORMAT DATE
  String formatDate(dynamic value) {
    if (value == null) return 'No date';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      return '${date.month.toString().padLeft(2, '0')}/'
          '${date.day.toString().padLeft(2, '0')}/'
          '${date.year} '
          '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return value.toString();
    }
  }

  // SUMMARY CARD
  Widget buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Card(
      elevation: 1,
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.lightPink,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: AppColors.burgundy,
                size: 25,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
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

  // SALE CARD
  Widget buildSaleCard(Map<String, dynamic> sale) {
    final id = sale['id'] as int;
    final productName = sale['product_name']?.toString() ??
        'Deleted Product';
    final quantity = int.tryParse(
          sale['quantity'].toString(),
        ) ??
        0;
    final unitPrice = double.tryParse(
          sale['unit_price'].toString(),
        ) ??
        0;
    final total = double.tryParse(
          sale['total_amount'].toString(),
        ) ??
        0;

    return Card(
      elevation: 1,
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.lightPink,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.burgundy,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'SALE-${id.toString().padLeft(3, '0')}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      showSaleDialog(sale: sale);
                    } else if (value == 'delete') {
                      deleteSale(id);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(height: 25),
            Text(
              productName,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Quantity: $quantity',
              style: const TextStyle(
                color: AppColors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Unit Price: ₱${unitPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    color: AppColors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Text(
                  '₱${total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppColors.burgundy,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              formatDate(sale['created_at']),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSales = sales.fold<double>(
      0,
      (sum, sale) {
        return sum +
            (double.tryParse(
                  sale['total_amount'].toString(),
                ) ??
                0);
      },
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sales',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Track and manage your sales transactions',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: products.isEmpty
                        ? null
                        : () => showSaleDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Record Sale'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.burgundy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (!isLoading)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cards = [
                      buildSummaryCard(
                        title: 'Total Sales',
                        value: '₱${totalSales.toStringAsFixed(2)}',
                        icon: Icons.payments_outlined,
                      ),
                      buildSummaryCard(
                        title: 'Transactions',
                        value: sales.length.toString(),
                        icon: Icons.receipt_long_outlined,
                      ),
                    ];

                    if (constraints.maxWidth < 650) {
                      return Column(
                        children: [
                          cards[0],
                          cards[1],
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 16),
                        Expanded(child: cards[1]),
                      ],
                    );
                  },
                ),

              const SizedBox(height: 20),
              const Text(
                'Recent Transactions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 14),

              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.burgundy,
                        ),
                      )
                    : sales.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 65,
                                  color: AppColors.grey,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'No sales records yet',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Your recorded sales will appear here.',
                                  style: TextStyle(
                                    color: AppColors.grey,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: products.isEmpty
                                      ? null
                                      : () => showSaleDialog(),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Record Sale'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.burgundy,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final width = constraints.maxWidth;

                              final columns = width >= 1100
                                  ? 3
                                  : width >= 650
                                      ? 2
                                      : 1;

                              return GridView.builder(
                                itemCount: sales.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: width < 650
                                      ? 1.5
                                      : width < 1100
                                          ? 1.15
                                          : 1.25,
                                ),
                                itemBuilder: (context, index) {
                                  return buildSaleCard(
                                    Map<String, dynamic>.from(
                                      sales[index],
                                    ),
                                  );
                                },
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
