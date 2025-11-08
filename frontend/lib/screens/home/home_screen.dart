import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../providers/category_provider.dart';
import '../banquet/banquet_form_screen.dart';
import '../retail/retail_form_screen.dart';
import '../travel/travel_form_screen.dart';
import '../../theme/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final categoryProvider = context.read<CategoryProvider>();
    categoryProvider.loadCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<CategoryProvider>();

    final List<Category> filteredCategories =
        categoryProvider.categories.where((Category category) {
      if (_searchQuery.isEmpty) return true;
      return category.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.fadedPrimaryBackground,
      appBar: AppBar(
        title: const Text(
          'EventNexus',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<CategoryProvider>().loadCategories(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SearchField(
                  controller: _searchController,
                  hasQuery: _searchQuery.isNotEmpty,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  onClear: () {
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                    });
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Categories',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                if (categoryProvider.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (categoryProvider.errorMessage != null)
                  Center(
                    child: Column(
                      children: [
                        Text(categoryProvider.errorMessage!),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => categoryProvider.loadCategories(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: filteredCategories
                        .map(
                          (category) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _CategoryCard(
                              category: category,
                              onTap: () {
                                _handleCategoryTap(category.slug);
                              },
                            ),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleCategoryTap(String slug) {
    switch (slug) {
      case 'banquets-venues':
        Navigator.of(context).pushNamed(BanquetFormScreen.routeName);
        break;
      case 'travel-stay':
        Navigator.of(context).pushNamed(TravelFormScreen.routeName);
        break;
      case 'retail-stores':
        Navigator.of(context).pushNamed(RetailFormScreen.routeName);
        break;
      default:
        break;
    }
  }
}

const Map<String, String> _categoryAssetBases = {
  'travel-stay': 'assets/images/travel',
  'banquets-venues': 'assets/images/banquet',
  'retail-stores': 'assets/images/retails',
};

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    this.onTap,
  });

  final Category category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: _buildImage(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  if (category.description != null && category.description!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(category.description!, style: const TextStyle(color: Colors.black54)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    final base = _categoryAssetBases[category.slug];
    if (base == null) return _fallbackPlaceholder();

    return _buildChainedImage(base, ['jpg', 'png', 'webp']);
  }

  Widget _buildChainedImage(String base, List<String> exts) {
    if (exts.isEmpty) return _fallbackPlaceholder();
    final current = '$base.${exts.first}';
    return Image.asset(
      current,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _buildChainedImage(base, exts.sublist(1)),
    );
  }

  Widget _fallbackPlaceholder() {
    return Container(
      color: AppColors.primary.withOpacity(0.08),
      child: Center(
        child: Text(
          category.title.substring(0, 1),
          style: const TextStyle(fontSize: 48, color: AppColors.primary),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: 'Search categories',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: hasQuery
            ? IconButton(
                onPressed: onClear,
                icon: const Icon(Icons.close),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE3E8EF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE3E8EF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
      onChanged: onChanged,
    );
  }
}

