// lib/screens/owner/add_edit_product_screen.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/app_models.dart';
import '../../providers/product_provider.dart';

class AddEditProductScreen extends StatefulWidget {
  final Product? product;
  const AddEditProductScreen({super.key, this.product});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();

  List<ProductVariant> _variants = [];
  Uint8List? _imageBytes;
  String? _imageFileName;
  bool _loading = false;
  bool _hasVariants = false;
  bool get _isEditing => widget.product != null;

  final _categories = ['Mithai', 'Dry Fruits', 'Chocolate', 'Namkeen', 'Bakery', 'Seasonal', 'Gift Box', 'Other'];
  final _units = ['per piece', 'per 100g', 'per 200g', 'per 250g', 'per 300g', 'per 500g', 'per kg', 'per 2kg', 'per 5kg', 'per box', 'per dozen', 'per pack'];
  final _weights = ['100g', '200g', '250g', '300g', '500g', '750g', '1kg', '1.5kg', '2kg', '5kg', 'per piece', 'per box', 'per dozen'];

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final p = widget.product!;
      _nameCtrl.text = p.name;
      _descCtrl.text = p.description;
      _priceCtrl.text = p.price.toStringAsFixed(0);
      _stockCtrl.text = p.stock.toString();
      _categoryCtrl.text = p.category;
      _unitCtrl.text = p.unit;
      if (p.hasVariants) {
        _hasVariants = true;
        _variants = List.from(p.variants);
      }
    } else {
      _unitCtrl.text = 'per piece';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _categoryCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _imageFileName = picked.name;
    });
  }

  Future<String?> _uploadImageBytes(Uint8List bytes, String productId) async {
    try {
      final supabase = Supabase.instance.client;
      final path = 'products/$productId.jpg';
      await supabase.storage.from('product-images').uploadBinary(
            path, bytes,
            fileOptions: const FileOptions(
                upsert: true, contentType: 'image/jpeg'),
          );
      return supabase.storage.from('product-images').getPublicUrl(path);
    } catch (e) {
      return null;
    }
  }

  void _addVariant() {
    final weightCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Add Weight Variant',
            style: TextStyle(
                color: Color(0xFF7D0000), fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogField(
              controller: weightCtrl,
              label: 'Weight / Size',
              hint: 'e.g. 250g',
              suffix: PopupMenuButton<String>(
                icon: const Icon(Icons.arrow_drop_down),
                onSelected: (v) => weightCtrl.text = v,
                itemBuilder: (ctx) => _weights
                    .map((w) => PopupMenuItem(value: w, child: Text(w)))
                    .toList(),
              ),
            ),
            const SizedBox(height: 14),
            _DialogField(
              controller: priceCtrl,
              label: 'Price (₹)',
              hint: '200',
              keyboard: TextInputType.number,
              prefix: const Text('₹ '),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel',
                  style: TextStyle(color: Colors.grey.shade600))),
          ElevatedButton(
            onPressed: () {
              if (weightCtrl.text.isNotEmpty && priceCtrl.text.isNotEmpty) {
                final price = double.tryParse(priceCtrl.text);
                if (price != null) {
                  setState(() {
                    _variants.add(ProductVariant(
                        weight: weightCtrl.text.trim(), price: price));
                  });
                  Navigator.pop(ctx);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7D0000),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editVariant(int index) {
    final variant = _variants[index];
    final weightCtrl = TextEditingController(text: variant.weight);
    final priceCtrl =
        TextEditingController(text: variant.price.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Variant',
            style: TextStyle(
                color: Color(0xFF7D0000), fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogField(
                controller: weightCtrl, label: 'Weight / Size', hint: '250g'),
            const SizedBox(height: 14),
            _DialogField(
              controller: priceCtrl,
              label: 'Price (₹)',
              hint: '200',
              keyboard: TextInputType.number,
              prefix: const Text('₹ '),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel',
                  style: TextStyle(color: Colors.grey.shade600))),
          ElevatedButton(
            onPressed: () {
              final price = double.tryParse(priceCtrl.text);
              if (price != null && weightCtrl.text.isNotEmpty) {
                setState(() {
                  _variants[index] = ProductVariant(
                      weight: weightCtrl.text.trim(), price: price);
                });
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7D0000),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEditing && _imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a product image'),
            backgroundColor: Colors.red),
      );
      return;
    }
    if (_hasVariants && _variants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please add at least one weight variant'),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _loading = true);
    final provider = context.read<ProductProvider>();
    String? error;

    try {
      final supabase = Supabase.instance.client;
      final id = _isEditing ? widget.product!.id : const Uuid().v4();

      String? imageUrl;
      if (_imageBytes != null) {
        imageUrl = await _uploadImageBytes(_imageBytes!, id);
        if (imageUrl == null) {
          setState(() => _loading = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Image upload failed'),
                  backgroundColor: Colors.red),
            );
          }
          return;
        }
      }

      final basePrice = _hasVariants && _variants.isNotEmpty
          ? _variants.map((v) => v.price).reduce((a, b) => a < b ? a : b)
          : double.parse(_priceCtrl.text);

      final data = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'price': basePrice,
        'category': _categoryCtrl.text.trim(),
        'unit': _unitCtrl.text.trim(),
        'stock': int.parse(_stockCtrl.text),
        'variants':
            _hasVariants ? _variants.map((v) => v.toMap()).toList() : [],
        'updated_at': DateTime.now().toIso8601String(),
        if (imageUrl != null) 'image_url': imageUrl,
      };

      if (_isEditing) {
        await supabase.from('products').update(data).eq('id', id);
      } else {
        data['id'] = id;
        data['image_url'] = imageUrl ?? '';
        data['is_available'] = true;
        data['created_at'] = DateTime.now().toIso8601String();
        await supabase.from('products').insert(data);
      }

      await provider.fetchProducts();
      error = null;
    } catch (e) {
      error = e.toString();
    }

    if (!mounted) return;
    setState(() => _loading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error), backgroundColor: Colors.red.shade700),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Product updated!' : 'Product added!'),
          backgroundColor: Colors.green.shade600,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7D0000),
      body: SafeArea(
        child: Column(
          children: [
            // ── HEADER ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFFD4AF37), width: 1.5),
                        color: Colors.white.withOpacity(0.1),
                      ),
                      child: const Icon(Icons.arrow_back,
                          color: Color(0xFFD4AF37), size: 20),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing ? 'EDIT PRODUCT' : 'ADD PRODUCT',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                      const Text(
                        'NETRAM MOLCHAND & SONS',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFFD4AF37),
                          letterSpacing: 2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── WHITE CONTENT ──
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F8F8),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // ── IMAGE PICKER ──
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: double.infinity,
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: const Color(0xFFD4AF37)
                                      .withOpacity(0.3),
                                  width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: _imageBytes != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.memory(_imageBytes!,
                                        fit: BoxFit.cover),
                                  )
                                : _isEditing &&
                                        widget.product!.imageUrl.isNotEmpty
                                    ? Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            child: Image.network(
                                                widget.product!.imageUrl,
                                                fit: BoxFit.cover),
                                          ),
                                          Container(
                                            decoration: BoxDecoration(
                                              color: Colors.black38,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: const Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.edit,
                                                    color: Colors.white,
                                                    size: 32),
                                                SizedBox(height: 8),
                                                Text('Tap to change photo',
                                                    style: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w600)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      )
                                    : Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 56,
                                            height: 56,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF7D0000)
                                                  .withOpacity(0.08),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                                Icons.add_a_photo_outlined,
                                                size: 28,
                                                color: Color(0xFF7D0000)),
                                          ),
                                          const SizedBox(height: 12),
                                          const Text('Tap to add product photo',
                                              style: TextStyle(
                                                  color: Color(0xFF7D0000),
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14)),
                                          const SizedBox(height: 4),
                                          Text('Choose from your gallery',
                                              style: TextStyle(
                                                  color: Colors.grey.shade400,
                                                  fontSize: 12)),
                                        ],
                                      ),
                          ),
                        ),
                        if (_imageFileName != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.attach_file,
                                  size: 14, color: Color(0xFF7D0000)),
                              const SizedBox(width: 4),
                              Text(_imageFileName!,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade500)),
                            ],
                          ),
                        ],

                        const SizedBox(height: 20),

                        // ── FORM FIELDS ──
                        _SectionHeader('Basic Information'),
                        const SizedBox(height: 12),

                        _FormCard(
                          child: Column(
                            children: [
                              _FormField(
                                label: 'Product Name',
                                controller: _nameCtrl,
                                hint: 'e.g. Kaju Katli',
                                icon: Icons.label_outline,
                                validator: (v) => v!.trim().isEmpty
                                    ? 'Enter product name'
                                    : null,
                              ),
                              _Divider(),
                              _FormField(
                                label: 'Description',
                                controller: _descCtrl,
                                hint: 'Describe this sweet...',
                                icon: Icons.description_outlined,
                                maxLines: 3,
                                validator: (v) => v!.trim().isEmpty
                                    ? 'Enter description'
                                    : null,
                              ),
                              _Divider(),
                              _FormFieldWithDropdown(
                                label: 'Category',
                                controller: _categoryCtrl,
                                hint: 'e.g. Mithai',
                                icon: Icons.category_outlined,
                                items: _categories,
                                onSelected: (v) =>
                                    setState(() => _categoryCtrl.text = v),
                                validator: (v) => v!.trim().isEmpty
                                    ? 'Enter category'
                                    : null,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),
                        _SectionHeader('Stock & Unit'),
                        const SizedBox(height: 12),

                        _FormCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: _FormField(
                                  label: 'Stock Qty',
                                  controller: _stockCtrl,
                                  hint: '50',
                                  icon: Icons.inventory_outlined,
                                  keyboard: TextInputType.number,
                                  validator: (v) {
                                    if (v!.isEmpty) return 'Enter stock';
                                    if (int.tryParse(v) == null)
                                      return 'Invalid';
                                    return null;
                                  },
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 60,
                                color: Colors.grey.shade100,
                              ),
                              Expanded(
                                child: _FormFieldWithDropdown(
                                  label: 'Unit / Sold As',
                                  controller: _unitCtrl,
                                  hint: 'per 250g',
                                  icon: Icons.scale_outlined,
                                  items: _units,
                                  onSelected: (v) =>
                                      setState(() => _unitCtrl.text = v),
                                  validator: (v) => v!.trim().isEmpty
                                      ? 'Enter unit'
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),
                        _SectionHeader('Pricing'),
                        const SizedBox(height: 12),

                        // Variants card
                        _FormCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Multiple Weight Options',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                          color: Color(0xFF2D1B14),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '250g ₹200, 500g ₹380, 1kg ₹700',
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade400),
                                      ),
                                    ],
                                  ),
                                  Switch(
                                    value: _hasVariants,
                                    onChanged: (v) => setState(() {
                                      _hasVariants = v;
                                      if (!v) _variants.clear();
                                    }),
                                    activeColor: const Color(0xFF7D0000),
                                  ),
                                ],
                              ),

                              if (!_hasVariants) ...[
                                Divider(
                                    height: 24, color: Colors.grey.shade100),
                                _FormField(
                                  label: 'Price (₹)',
                                  controller: _priceCtrl,
                                  hint: '100',
                                  icon: Icons.currency_rupee,
                                  keyboard: TextInputType.number,
                                  validator: (v) {
                                    if (!_hasVariants) {
                                      if (v!.isEmpty) return 'Enter price';
                                      if (double.tryParse(v) == null)
                                        return 'Invalid price';
                                    }
                                    return null;
                                  },
                                ),
                              ],

                              if (_hasVariants) ...[
                                Divider(
                                    height: 20, color: Colors.grey.shade100),
                                if (_variants.isEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'No variants added yet\nTap below to add weight options',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            color: Colors.grey.shade400,
                                            fontSize: 13),
                                      ),
                                    ),
                                  )
                                else
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: _variants.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (ctx, i) {
                                      final v = _variants[i];
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF7D0000)
                                              .withOpacity(0.04),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                              color: const Color(0xFF7D0000)
                                                  .withOpacity(0.1)),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 32,
                                              height: 32,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF7D0000)
                                                    .withOpacity(0.08),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: const Icon(
                                                  Icons.scale_outlined,
                                                  size: 16,
                                                  color: Color(0xFF7D0000)),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(v.weight,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          Color(0xFF2D1B14))),
                                            ),
                                            Text(
                                              '₹${v.price.toStringAsFixed(0)}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF7D0000),
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            GestureDetector(
                                              onTap: () => _editVariant(i),
                                              child: Container(
                                                width: 28,
                                                height: 28,
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFF7D0000)
                                                      .withOpacity(0.08),
                                                  borderRadius:
                                                      BorderRadius.circular(7),
                                                ),
                                                child: const Icon(
                                                    Icons.edit_outlined,
                                                    size: 14,
                                                    color: Color(0xFF7D0000)),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            GestureDetector(
                                              onTap: () => setState(
                                                  () => _variants.removeAt(i)),
                                              child: Container(
                                                width: 28,
                                                height: 28,
                                                decoration: BoxDecoration(
                                                  color: Colors.red.shade50,
                                                  borderRadius:
                                                      BorderRadius.circular(7),
                                                ),
                                                child: Icon(
                                                    Icons.delete_outline,
                                                    size: 14,
                                                    color: Colors.red.shade400),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),

                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  onPressed: _addVariant,
                                  icon: const Icon(Icons.add,
                                      color: Color(0xFF7D0000), size: 18),
                                  label: const Text('Add Weight Option',
                                      style: TextStyle(
                                          color: Color(0xFF7D0000),
                                          fontWeight: FontWeight.w700)),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                        color: Color(0xFF7D0000)),
                                    minimumSize:
                                        const Size(double.infinity, 44),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Save button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _loading ? null : _save,
                            icon: _loading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2))
                                : Icon(
                                    _isEditing
                                        ? Icons.save_outlined
                                        : Icons.add_rounded,
                                    size: 20),
                            label: Text(
                              _isEditing ? 'SAVE CHANGES' : 'ADD PRODUCT',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7D0000),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helper Widgets ──

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: const Color(0xFF7D0000),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D1B14),
              )),
        ],
      );
}

class _FormCard extends StatelessWidget {
  final Widget child;
  const _FormCard({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child,
      );
}

class _FormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType keyboard;
  final int maxLines;
  final String? Function(String?)? validator;

  const _FormField({
    required this.label,
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboard = TextInputType.text,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(fontSize: 14, color: Color(0xFF2D1B14)),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade300, fontSize: 13),
          prefixIcon: Icon(icon, color: const Color(0xFF7D0000), size: 18),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
        ),
      ),
    );
  }
}

class _FormFieldWithDropdown extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final List<String> items;
  final ValueChanged<String> onSelected;
  final String? Function(String?)? validator;

  const _FormFieldWithDropdown({
    required this.label,
    required this.controller,
    required this.hint,
    required this.icon,
    required this.items,
    required this.onSelected,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TextFormField(
        controller: controller,
        validator: validator,
        style: const TextStyle(fontSize: 14, color: Color(0xFF2D1B14)),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade300, fontSize: 13),
          prefixIcon: Icon(icon, color: const Color(0xFF7D0000), size: 18),
          suffixIcon: PopupMenuButton<String>(
            icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF7D0000)),
            onSelected: onSelected,
            itemBuilder: (ctx) =>
                items.map((v) => PopupMenuItem(value: v, child: Text(v))).toList(),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: Colors.grey.shade100);
}

class _DialogField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType keyboard;
  final Widget? suffix;
  final Widget? prefix;

  const _DialogField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboard = TextInputType.text,
    this.suffix,
    this.prefix,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        hintText: hint,
        prefixText: prefix is Text ? (prefix as Text).data : null,
        suffixIcon: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF7D0000), width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
      ),
    );
  }
}