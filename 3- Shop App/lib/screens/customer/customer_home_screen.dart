import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shop_app_flutter/providers/cart_provider.dart';
import 'package:shop_app_flutter/screens/auth/login_screen.dart';
import 'package:shop_app_flutter/screens/customer/checkout_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  String _storeName = 'متجري';
  String _searchQuery = '';
  String _selectedCategoryId = 'all';

  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final settingsRes = await Supabase.instance.client.from('store_settings').select('store_name').limit(1).maybeSingle();
      if (settingsRes != null && settingsRes['store_name'] != null) {
        _storeName = settingsRes['store_name'];
      }

      final catRes = await Supabase.instance.client.from('categories').select('*').order('name');
      final prodRes = await Supabase.instance.client.from('products').select('*').eq('is_available', true).order('name');

      if (mounted) {
        setState(() {
          _categories = List<Map<String, dynamic>>.from(catRes);
          _products = List<Map<String, dynamic>>.from(prodRes);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showProductDetails(Map<String, dynamic> product) async {
    // جلب الخيارات من قاعدة البيانات
    List<Map<String, dynamic>> variants = [];
    try {
      final vRes = await Supabase.instance.client
          .from('product_variants')
          .select()
          .eq('product_id', product['id']);
      variants = List<Map<String, dynamic>>.from(vRes);
    } catch (_) {}

    if (!mounted) return;

    final imageUrls = (product['image_urls'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        int quantity = 1;
        int currentImageIndex = 0;
        final PageController pageCtrl = PageController();
        // Map: variantName -> selected option map {option, price_change}
        final Map<String, Map<String, dynamic>> selectedOptions = {};

        return StatefulBuilder(
          builder: (ctx, setModalState) {
            // حساب السعر الإجمالي مع الخيارات
            double basePrice = double.tryParse(product['price'].toString()) ?? 0;
            double extraPrice = 0;
            for (var opt in selectedOptions.values) {
              extraPrice += double.tryParse(opt['price_change'].toString()) ?? 0;
            }
            double totalPrice = (basePrice + extraPrice) * quantity;

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              height: MediaQuery.of(context).size.height * 0.90,
              child: Column(
                children: [
                  // Handle bar
                  Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Content (scrollable)
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ========== صور المنتج (Carousel) ==========
                          if (imageUrls.isNotEmpty) ...[
                            SizedBox(
                              height: 250,
                              child: Stack(
                                children: [
                                  PageView.builder(
                                    controller: pageCtrl,
                                    itemCount: imageUrls.length,
                                    onPageChanged: (i) =>
                                        setModalState(() => currentImageIndex = i),
                                    itemBuilder: (_, i) => ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        imageUrls[i],
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        errorBuilder: (_, __, ___) =>
                                            Container(color: Colors.grey[200], child: const Icon(Icons.broken_image, size: 60)),
                                      ),
                                    ),
                                  ),
                                  // مؤشر الصور
                                  if (imageUrls.length > 1)
                                    Positioned(
                                      bottom: 10,
                                      left: 0,
                                      right: 0,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: List.generate(
                                          imageUrls.length,
                                          (i) => AnimatedContainer(
                                            duration: const Duration(milliseconds: 200),
                                            margin: const EdgeInsets.symmetric(horizontal: 3),
                                            width: currentImageIndex == i ? 20 : 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: currentImageIndex == i
                                                  ? Theme.of(context).colorScheme.secondary
                                                  : Colors.white.withOpacity(0.7),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          // ========== اسم المنتج والسعر ==========
                          Text(
                            product['name'],
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${basePrice.toStringAsFixed(2)} ج.م',
                            style: const TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          if (product['description'] != null &&
                              product['description'].toString().isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              product['description'],
                              style: const TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                          ],

                          // ========== الخيارات (Variants) ==========
                          if (variants.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Divider(),
                            ...variants.map((variant) {
                              final options =
                                  (variant['options'] as List<dynamic>?) ?? [];
                              final groupName = variant['name'] as String;
                              final selectedOpt = selectedOptions[groupName];

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    groupName,
                                    style: const TextStyle(
                                        fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: options.map((opt) {
                                      final optMap = Map<String, dynamic>.from(opt);
                                      final optName = optMap['option'] as String;
                                      final priceChange = double.tryParse(
                                              optMap['price_change'].toString()) ??
                                          0;
                                      final isSelected =
                                          selectedOpt?['option'] == optName;

                                      return GestureDetector(
                                        onTap: () {
                                          setModalState(() {
                                            selectedOptions[groupName] = optMap;
                                          });
                                        },
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 150),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? Theme.of(context).primaryColor
                                                : Colors.white,
                                            border: Border.all(
                                              color: isSelected
                                                  ? Theme.of(context).primaryColor
                                                  : Colors.grey[300]!,
                                              width: 2,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(30),
                                          ),
                                          child: Text(
                                            priceChange == 0
                                                ? optName
                                                : '$optName (${priceChange > 0 ? '+' : ''}${priceChange.toStringAsFixed(0)} ج.م)',
                                            style: TextStyle(
                                              color: isSelected
                                                  ? Theme.of(context).colorScheme.secondary
                                                  : Colors.black,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              );
                            }),
                            const Divider(),
                          ],

                          // ========== الكمية ==========
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('الكمية:',
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold)),
                              Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey[300]!),
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: Row(
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            if (quantity > 1)
                                              setModalState(() => quantity--);
                                          },
                                          icon: const Icon(Icons.remove),
                                          iconSize: 20,
                                        ),
                                        SizedBox(
                                          width: 30,
                                          child: Text(
                                            '$quantity',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () =>
                                              setModalState(() => quantity++),
                                          icon: const Icon(Icons.add),
                                          iconSize: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ========== زر الإضافة للسلة ==========
                  Container(
                    padding:
                        const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -5),
                        )
                      ],
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 55),
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Theme.of(context).colorScheme.secondary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: () {
                        Provider.of<CartProvider>(context, listen: false).addItem(
                          product['id'],
                          product['name'],
                          basePrice + extraPrice,
                          imageUrls.isNotEmpty ? imageUrls.first : null,
                          quantity,
                          selectedOptions: selectedOptions.isNotEmpty
                              ? selectedOptions
                              : null,
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'تمت إضافة ${product['name']} للسلة ✓', style: TextStyle(color: Theme.of(context).primaryColor)),
                            backgroundColor: Theme.of(context).colorScheme.secondary,
                            duration: const Duration(seconds: 2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.shopping_bag_outlined),
                          const SizedBox(width: 8),
                          Text(
                            'إضافة للسلة  •  ${totalPrice.toStringAsFixed(2)} ج.م',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return const CartSheet();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartItemCount = context.watch<CartProvider>().itemCount;

    List<Map<String, dynamic>> displayedProducts = _products;
    if (_selectedCategoryId != 'all') {
      displayedProducts = displayedProducts.where((p) => p['category_id'] == _selectedCategoryId).toList();
    }
    if (_searchQuery.isNotEmpty) {
      displayedProducts = displayedProducts.where((p) => p['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(_storeName, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'دخول الإدارة',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(icon: Icon(Icons.shopping_bag_outlined, color: Theme.of(context).primaryColor), onPressed: _showCart),
              if (cartItemCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondary, shape: BoxShape.circle),
                    child: Text('$cartItemCount', style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                )
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'ابحث عن ما يميز إطلالتك...',
                      prefixIcon: Icon(Icons.search, color: Theme.of(context).primaryColor),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      _CategoryChip(
                        label: 'الكل',
                        isSelected: _selectedCategoryId == 'all',
                        onTap: () => setState(() => _selectedCategoryId = 'all'),
                      ),
                      ..._categories.map((c) => _CategoryChip(
                        label: c['name'],
                        isSelected: _selectedCategoryId == c['id'],
                        onTap: () => setState(() => _selectedCategoryId = c['id']),
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: displayedProducts.isEmpty
                      ? const Center(child: Text('لا توجد منتجات تطابق بحثك'))
                      : GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.75,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          itemCount: displayedProducts.length,
                          itemBuilder: (context, index) {
                            final p = displayedProducts[index];
                            return GestureDetector(
                              onTap: () => _showProductDetails(p),
                              child: Card(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                elevation: 4,
                                shadowColor: Colors.black12,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                        child: p['image_urls'] != null && (p['image_urls'] as List).isNotEmpty
                                            ? Image.network((p['image_urls'] as List).first, fit: BoxFit.cover)
                                            : Container(color: Colors.grey[100], child: Icon(Icons.local_mall_outlined, size: 50, color: Theme.of(context).primaryColor.withOpacity(0.5))),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(p['name'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).primaryColor), maxLines: 1, overflow: TextOverflow.ellipsis),
                                          const SizedBox(height: 6),
                                          Text('${p['price']} ج.م', style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.bold, fontSize: 15)),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isSelected ? Theme.of(context).primaryColor : Colors.grey[300]!),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Theme.of(context).colorScheme.secondary : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class CartSheet extends StatelessWidget {
  const CartSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('سلة المشتريات',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Spacer(),
              if (cart.itemCount > 0)
                TextButton.icon(
                  icon: const Icon(Icons.delete_sweep, color: Colors.red),
                  label: const Text('مسح الكل', style: TextStyle(color: Colors.red)),
                  onPressed: () => cart.clear(),
                )
            ],
          ),
          const Divider(),
          if (cart.itemCount == 0)
            const Expanded(
                child: Center(
                    child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shopping_cart_outlined, size: 60, color: Colors.grey),
                SizedBox(height: 12),
                Text('سلتك فارغة!',
                    style: TextStyle(color: Colors.grey, fontSize: 18)),
              ],
            )))
          else ...[
            Expanded(
              child: ListView.builder(
                itemCount: cart.items.length,
                itemBuilder: (context, index) {
                  final item = cart.items.values.toList()[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: item.imageUrl != null
                            ? Image.network(item.imageUrl!,
                                width: 55, height: 55, fit: BoxFit.cover)
                            : Container(
                                width: 55,
                                height: 55,
                                color: Colors.grey[200],
                                child: const Icon(Icons.image, color: Colors.grey)),
                      ),
                      title: Text(item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (item.optionsSummary.isNotEmpty)
                            Text(item.optionsSummary,
                                style: const TextStyle(
                                    color: Colors.blue, fontSize: 12)),
                          Text(
                              '${item.unitPrice.toStringAsFixed(2)} ج.م × ${item.quantity}'),
                        ],
                      ),
                      isThreeLine: item.optionsSummary.isNotEmpty,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${item.totalPrice.toStringAsFixed(2)} ج.م',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => cart.removeItem(item.cartKey),
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                 const Text('الإجمالي:',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text('${cart.totalAmount.toStringAsFixed(2)} ج.م',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor)),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30))),
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CheckoutScreen()));
              },
              child: const Text('إتمام الطلب',
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1)),
            )
          ]
        ],
      ),
    );
  }
}
