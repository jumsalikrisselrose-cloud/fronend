
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/app_colors.dart';
import '../../services/product_service.dart';
import '../../services/api_service.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<dynamic> products = [];

  bool isLoading = true;
  String searchQuery = '';

  final TextEditingController searchController = TextEditingController();
  final ImagePicker imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // IMAGE BASE URL
  String getImageUrl(String imagePath) {
    if (imagePath.startsWith('http://') ||
        imagePath.startsWith('https://')) {
      return imagePath;
    }

    final serverUrl = ApiService.baseUrl.replaceFirst('/api/v1', '');

    final path = imagePath.startsWith('/')
        ? imagePath
        : '/$imagePath';

    return '$serverUrl$path';
  }

  // LOAD PRODUCTS
  Future<void> loadProducts() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final result = await ProductService.getProducts(
        search: searchQuery,
      );

      if (!mounted) return;

      setState(() {
        products = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load products: $e'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  // PICK IMAGE
  Future<XFile?> pickProductImage() async {
    try {
      return await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );
    } catch (e) {
      if (!mounted) return null;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to select image: $e'),
          backgroundColor: AppColors.red,
        ),
      );

      return null;
    }
  }

  // ADD OR EDIT PRODUCT
  void showProductDialog({Map<String, dynamic>? product}) {
    final bool isEditing = product != null;

    final nameController = TextEditingController(
      text: product?['name']?.toString() ?? '',
    );

    final priceController = TextEditingController(
      text: product?['price']?.toString() ?? '',
    );

    final stockController = TextEditingController(
      text: product?['stock']?.toString() ?? '',
    );

    XFile? selectedImage;
    Uint8List? selectedImageBytes;

    bool dialogIsSaving = false;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContentContext, setDialogState) {
            return AlertDialog(
              title: Text(
                isEditing ? 'Edit Product' : 'Add Product',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // IMAGE PREVIEW
                      Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          color: AppColors.lightPink,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: selectedImageBytes != null
                            ? Image.memory(
                                selectedImageBytes!,
                                fit: BoxFit.cover,
                              )
                            : isEditing &&
                                    product['image_path'] != null &&
                                    product['image_path'].toString().isNotEmpty
                                ? Image.network(
                                    getImageUrl(
                                      product['image_path'].toString(),
                                    ),
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.broken_image_outlined,
                                        size: 60,
                                        color: AppColors.grey,
                                      );
                                    },
                                  )
                                : const Center(
                                    child: Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 60,
                                      color: AppColors.burgundy,
                                    ),
                                  ),
                      ),

                      const SizedBox(height: 12),

                      // IMAGE PICKER
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: dialogIsSaving || isEditing
                              ? null
                              : () async {
                                  final image = await pickProductImage();

                                  if (image == null) return;

                                  final bytes = await image.readAsBytes();

                                  setDialogState(() {
                                    selectedImage = image;
                                    selectedImageBytes = bytes;
                                  });
                                },
                          icon: const Icon(Icons.upload_file),
                          label: Text(
                            isEditing
                                ? 'Image replacement not enabled'
                                : selectedImage == null
                                    ? 'Upload Product Photo'
                                    : 'Change Photo',
                          ),
                        ),
                      ),

                      if (selectedImage != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          selectedImage!.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],

                      const SizedBox(height: 20),

                      // PRODUCT NAME
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Product Name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.inventory_2_outlined),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // PRICE
                      TextField(
                        controller: priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}'),
                          ),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Price (₱)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // STOCK
                      TextField(
                        controller: stockController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Stock Quantity',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.warehouse_outlined),
                        ),
                      ),
                    ],
                  ),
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
                  onPressed: dialogIsSaving
                      ? null
                      : () async {
                          final name = nameController.text.trim();

                          final price = double.tryParse(
                            priceController.text.trim(),
                          );

                          final stock = int.tryParse(
                            stockController.text.trim(),
                          );

                          if (name.isEmpty ||
                              price == null ||
                              stock == null ||
                              price < 0 ||
                              stock < 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please enter a valid name, price, and stock.',
                                ),
                              ),
                            );
                            return;
                          }

                          setDialogState(() {
                            dialogIsSaving = true;
                          });

                          try {
                            if (isEditing) {
                              await ProductService.updateProduct(
                                id: product['id'] as int,
                                name: name,
                                price: price,
                                stock: stock,
                              );
                            } else {
                              await ProductService.addProductWithImage(
                                name: name,
                                price: price,
                                stock: stock,
                                imageBytes: selectedImageBytes,
                                imageName: selectedImage?.name,
                              );
                            }

                            if (!mounted) return;

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }

                            await loadProducts();

                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEditing
                                      ? 'Product updated successfully!'
                                      : 'Product added successfully!',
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
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEditing ? 'Update' : 'Save Product'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      priceController.dispose();
      stockController.dispose();
    });
  }

  // DELETE PRODUCT
  Future<void> deleteProduct(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Product'),
          content: const Text(
            'Are you sure you want to delete this product?',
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
      await ProductService.deleteProduct(id);

      if (!mounted) return;

      await loadProducts();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product deleted successfully!'),
          backgroundColor: AppColors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete product: $e'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  // PRODUCT IMAGE
  Widget buildProductImage(String? imagePath) {
    if (imagePath == null || imagePath.trim().isEmpty) {
      return Container(
        color: AppColors.lightPink,
        child: const Center(
          child: Icon(
            Icons.add_a_photo_outlined,
            size: 55,
            color: AppColors.burgundy,
          ),
        ),
      );
    }

    return Image.network(
      getImageUrl(imagePath),
      width: double.infinity,
      height: 165,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Container(
          color: AppColors.lightPink,
          child: const Center(
            child: CircularProgressIndicator(
              color: AppColors.burgundy,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: AppColors.lightPink,
          child: const Center(
            child: Icon(
              Icons.broken_image_outlined,
              size: 55,
              color: AppColors.burgundy,
            ),
          ),
        );
      },
    );
  }

  // PRODUCT CARD
  Widget buildProductCard(Map<String, dynamic> product) {
    final name = product['name']?.toString() ?? 'Unnamed Product';

    final price = double.tryParse(
          product['price']?.toString() ?? '0',
        ) ??
        0;

    final stock = int.tryParse(
          product['stock']?.toString() ?? '0',
        ) ??
        0;

    final id = product['id'] as int;

    final imagePath = product['image_path']?.toString();

    final isLowStock = stock <= 5;

    return Card(
      elevation: 2,
      color: AppColors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // PRODUCT IMAGE
          SizedBox(
            width: double.infinity,
            height: 165,
            child: buildProductImage(imagePath),
          ),

          // PRODUCT DETAILS
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                      ),

                      PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        onSelected: (value) {
                          if (value == 'edit') {
                            showProductDialog(product: product);
                          } else if (value == 'delete') {
                            deleteProduct(id);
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
                                Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                SizedBox(width: 8),
                                Text('Delete'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  Text(
                    '₱${price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.burgundy,
                    ),
                  ),

                  const Spacer(),

                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_outlined,
                        size: 17,
                        color: AppColors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Stock: $stock',
                        style: const TextStyle(
                          color: AppColors.dark,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isLowStock
                              ? const Color(0xFFFFEBEE)
                              : const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isLowStock ? 'Low Stock' : 'Available',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isLowStock
                                ? AppColors.red
                                : AppColors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Products',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Manage your product inventory',
                          style: TextStyle(
                            color: AppColors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  ElevatedButton.icon(
                    onPressed: () => showProductDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Product'),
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

              // SEARCH
              SizedBox(
                width: 450,
                child: TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });

                    loadProducts();
                  },
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              searchController.clear();

                              setState(() {
                                searchQuery = '';
                              });

                              loadProducts();
                            },
                            icon: const Icon(Icons.close),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // PRODUCTS GRID
              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.burgundy,
                        ),
                      )
                    : products.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.inventory_2_outlined,
                                  size: 65,
                                  color: AppColors.grey,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'No products found',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Add your first product to get started.',
                                  style: TextStyle(
                                    color: AppColors.grey,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () => showProductDialog(),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add Product'),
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
                                  ? 4
                                  : width >= 750
                                      ? 3
                                      : width >= 500
                                          ? 2
                                          : 1;

                              return GridView.builder(
                                itemCount: products.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  mainAxisExtent: 330,
                                ),
                                itemBuilder: (context, index) {
                                  return buildProductCard(
                                    Map<String, dynamic>.from(
                                      products[index],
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
