import 'package:flutter/material.dart';
import '../services/inventory_service.dart';
import '../models/grouped_inventory.dart';
import 'product_lots_screen.dart';
import '../l10n/app_localizations.dart';
import '../widgets/expiry_status_chip.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final InventoryService _inventoryService = InventoryService();
  final TextEditingController _searchController = TextEditingController();
  List<GroupedInventoryResponse> _products = [];
  bool _isLoading = true;
  String _filter = 'all';
  String _locationFilter = 'all';
  /// SCRUM-192: 'list' | 'categories'
  String _viewMode = 'list';
  String _categoryFilter = 'all';
  String _sortOrder = 'asc';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadInventory();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInventory() async {
    print('[InventoryScreen] 🔵 Iniciando carga de inventario agrupado');
    setState(() => _isLoading = true);
    try {
      final products = await _inventoryService.getGroupedInventory();
      print('[InventoryScreen] ✅ Productos cargados: ${products.length}');
      setState(() {
        _products = products;
        final hasSelectedLocation = _locationFilter == 'all' ||
            _availableLocations.any((location) => location == _locationFilter);
        if (!hasSelectedLocation) {
          _locationFilter = 'all';
        }
        final hasSelectedCategory = _categoryFilter == 'all' ||
            _availableCategoryKeys.contains(_categoryFilter);
        if (!hasSelectedCategory) {
          _categoryFilter = 'all';
        }
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      print('[InventoryScreen] ❌ Error al cargar: $e');
      print('[InventoryScreen] 📍 StackTrace: $stackTrace');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  List<String> get _availableLocations {
    final locations = _products
        .expand((product) => product.lots)
        .map((lot) => lot.locationName?.trim())
        .whereType<String>()
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();

    locations.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return locations;
  }

  List<GroupedInventoryResponse> get _filteredProducts {
    List<GroupedInventoryResponse> filtered;
    
    // Filtrar por tipo
    switch (_filter) {
      case 'with_date':
        filtered = _products.where((p) => p.lots.any((l) => l.expirationDate != null)).toList();
        break;
      case 'without_date':
        filtered = _products.where((p) => p.lots.any((l) => l.expirationDate == null)).toList();
        break;
      case 'expired':
        filtered = _products.where((p) => p.lots.any((l) => 
          l.daysUntilExpiration != null && l.daysUntilExpiration! < 0
        )).toList();
        break;
      case 'all':
      default:
        filtered = _products;
    }
    
    // Filtrar por búsqueda (nombre, marca, categoría)
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) {
        final name = p.productName.toLowerCase();
        final brand = p.productBrand?.toLowerCase() ?? '';
        final category = p.category?.toLowerCase() ?? '';
        return name.contains(_searchQuery) ||
            brand.contains(_searchQuery) ||
            category.contains(_searchQuery);
      }).toList();
    }

    // Filtrar por ubicación seleccionada
    if (_locationFilter != 'all') {
      filtered = filtered.where((p) {
        return p.lots.any((lot) => lot.locationName == _locationFilter);
      }).toList();
    }

    // SCRUM-192: filtro CAT (solo en vista lista; en categorías se agrupa)
    if (_viewMode == 'list' && _categoryFilter != 'all') {
      filtered = filtered.where((p) => _categoryKey(p) == _categoryFilter).toList();
    }
    
    // Ordenar por fecha de caducidad
    filtered.sort((a, b) {
      final dateA = a.nextExpirationDate != null ? DateTime.tryParse(a.nextExpirationDate!) : null;
      final dateB = b.nextExpirationDate != null ? DateTime.tryParse(b.nextExpirationDate!) : null;
      
      // Sin fecha van al final
      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;
      
      return _sortOrder == 'asc' ? dateA.compareTo(dateB) : dateB.compareTo(dateA);
    });
    
    return filtered;
  }

  static const _uncategorizedKey = '__uncategorized__';

  /// Sinónimos ES/EN → clave canónica (SCRUM-206). Agrupa Fruits/fruits/fruta juntos.
  static const Map<String, String> _categorySynonyms = {
    'fruta': 'fruta',
    'frutas': 'fruta',
    'fruit': 'fruta',
    'fruits': 'fruta',
    'bebidas': 'bebidas',
    'bebida': 'bebidas',
    'drinks': 'bebidas',
    'drink': 'bebidas',
    'beverage': 'bebidas',
    'beverages': 'bebidas',
    'lácteos': 'lácteos',
    'lacteos': 'lácteos',
    'lácteo': 'lácteos',
    'lacteo': 'lácteos',
    'dairy': 'lácteos',
    'carne': 'carne',
    'carnes': 'carne',
    'meat': 'carne',
    'meats': 'carne',
    'otros': 'otros',
    'other': 'otros',
    'others': 'otros',
  };

  String _categoryKey(GroupedInventoryResponse product) {
    // Zumos/néctares → Bebidas (no Fruta), aunque el catálogo diga fruit/fruta.
    if (_looksLikeJuice(product.productName)) {
      return 'bebidas';
    }
    final c = product.category?.trim();
    if (c == null || c.isEmpty) return _uncategorizedKey;
    final lower = c.toLowerCase();
    return _categorySynonyms[lower] ?? lower;
  }

  /// Heurística UI (SCRUM-206): tickets Mercadona tipo PIÑA S/AZ, 5 FRUTAS P6, ZUMO…
  static bool _looksLikeJuice(String? name) {
    if (name == null || name.trim().isEmpty) return false;
    final n = name.toUpperCase();
    if (n.contains('ZUMO') || n.contains('NECTAR') || n.contains('NÉCTAR')) {
      return true;
    }
    if (n.contains('5 FRUTAS') || n.contains('MULTIFRUT')) {
      return true;
    }
    // S/AZ solo si el nombre parece fruta/zumo (evitar galletas S/AZ, etc.)
    final sugarFree = n.contains('S/AZ') || n.contains('S/ AZ');
    if (!sugarFree) return false;
    const fruitHints = [
      'PIÑA', 'PINA', 'NARANJA', 'MANZANA', 'MELOCOTON', 'MELOCOTÓN',
      'FRUTA', 'UVA', 'TOMATE', 'LIMON', 'LIMÓN', 'POMELO',
    ];
    return fruitHints.any(n.contains);
  }

  String _categoryLabelForKey(String key, AppLocalizations l10n) {
    if (key == _uncategorizedKey) return l10n.uncategorized;
    if (key.isEmpty) return key;
    return '${key[0].toUpperCase()}${key.substring(1)}';
  }

  List<String> get _availableCategoryKeys {
    final keys = _products.map(_categoryKey).toSet().toList();
    keys.sort((a, b) {
      if (a == _uncategorizedKey) return 1;
      if (b == _uncategorizedKey) return -1;
      return a.toLowerCase().compareTo(b.toLowerCase());
    });
    return keys;
  }

  Map<String, List<GroupedInventoryResponse>> _groupByCategory(
    List<GroupedInventoryResponse> products,
  ) {
    final map = <String, List<GroupedInventoryResponse>>{};
    for (final p in products) {
      map.putIfAbsent(_categoryKey(p), () => []).add(p);
    }
    final sortedKeys = map.keys.toList()
      ..sort((a, b) {
        if (a == _uncategorizedKey) return 1;
        if (b == _uncategorizedKey) return -1;
        return a.toLowerCase().compareTo(b.toLowerCase());
      });
    return {for (final k in sortedKeys) k: map[k]!};
  }

  LotDetail? _lotForNextExpiration(GroupedInventoryResponse product) {
    final next = product.nextExpirationDate;
    if (next == null || product.lots.isEmpty) {
      return product.lots.isNotEmpty ? product.lots.first : null;
    }
    for (final lot in product.lots) {
      if (lot.expirationDate == next) return lot;
    }
    LotDetail? best;
    for (final lot in product.lots) {
      if (lot.daysUntilExpiration == null) continue;
      if (best == null ||
          lot.daysUntilExpiration! < (best.daysUntilExpiration ?? 999999)) {
        best = lot;
      }
    }
    return best ?? product.lots.first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.inventory),
        actions: [
          IconButton(
            icon: Icon(_sortOrder == 'asc' ? Icons.arrow_upward : Icons.arrow_downward),
            tooltip: _sortOrder == 'asc' ? l10n.nearestFirst : l10n.farthestFirst,
            onPressed: () {
              setState(() {
                _sortOrder = _sortOrder == 'asc' ? 'desc' : 'asc';
              });
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _filter = value);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'all',
                child: Row(
                  children: [
                    Icon(Icons.list, color: _filter == 'all' ? Colors.blue : null),
                    const SizedBox(width: 8),
                    Text(l10n.all),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'with_date',
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: _filter == 'with_date' ? Colors.blue : null),
                    const SizedBox(width: 8),
                    Text(l10n.withDate),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'without_date',
                child: Row(
                  children: [
                    Icon(Icons.help_outline, color: _filter == 'without_date' ? Colors.blue : null),
                    const SizedBox(width: 8),
                    Text(l10n.withoutDate),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'expired',
                child: Row(
                  children: [
                    Icon(Icons.error, color: _filter == 'expired' ? Colors.blue : null),
                    const SizedBox(width: 8),
                    Text(l10n.expired),
                  ],
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            icon: Icon(
              Icons.category_outlined,
              color: _categoryFilter != 'all' ? Colors.blue : null,
            ),
            tooltip: l10n.category,
            onSelected: (value) {
              setState(() {
                _categoryFilter = value;
                if (value != 'all') {
                  _viewMode = 'list';
                }
              });
            },
            itemBuilder: (context) {
              return [
                PopupMenuItem(
                  value: 'all',
                  child: Row(
                    children: [
                      Icon(Icons.apps, color: _categoryFilter == 'all' ? Colors.blue : null),
                      const SizedBox(width: 8),
                      Text(l10n.categoryFilterAll),
                    ],
                  ),
                ),
                ..._availableCategoryKeys.map(
                  (key) => PopupMenuItem(
                    value: key,
                    child: Row(
                      children: [
                        Icon(
                          Icons.label_outline,
                          color: _categoryFilter == key ? Colors.blue : null,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_categoryLabelForKey(key, l10n))),
                      ],
                    ),
                  ),
                ),
              ];
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: l10n.refresh,
            onPressed: _loadInventory,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_availableLocations.isNotEmpty)
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(l10n.all),
                            selected: _locationFilter == 'all',
                            onSelected: (_) => setState(() => _locationFilter = 'all'),
                          ),
                        ),
                        ..._availableLocations.map(
                          (location) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              avatar: const Icon(Icons.location_on, size: 16),
                              label: Text(location),
                              selected: _locationFilter == location,
                              onSelected: (_) => setState(() => _locationFilter = location),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'list',
                        label: Text(l10n.inventoryViewList),
                        icon: const Icon(Icons.view_list, size: 18),
                      ),
                      ButtonSegment(
                        value: 'categories',
                        label: Text(l10n.inventoryViewCategories),
                        icon: const Icon(Icons.category, size: 18),
                      ),
                    ],
                    selected: {_viewMode},
                    onSelectionChanged: (selected) {
                      setState(() => _viewMode = selected.first);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: l10n.searchHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => _searchController.clear(),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                Expanded(child: _buildInventoryBody(l10n)),
              ],
            ),
    );
  }

  Widget _buildInventoryBody(AppLocalizations l10n) {
    final products = _filteredProducts;
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inventory_2, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty || _categoryFilter != 'all'
                  ? l10n.noProductsFound
                  : l10n.noProducts,
              style: const TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (_viewMode == 'categories') {
      final grouped = _groupByCategory(products);
      return ListView(
        padding: const EdgeInsets.all(8),
        children: grouped.entries.map((entry) {
          final label = _categoryLabelForKey(entry.key, l10n);
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ExpansionTile(
              leading: const Icon(Icons.folder_outlined),
              title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(l10n.productsCount(entry.value.length)),
              children: entry.value.map((p) => _buildProductTile(p, l10n)).toList(),
            ),
          );
        }).toList(),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: products.length,
      itemBuilder: (context, index) => _buildProductTile(products[index], l10n),
    );
  }

  Widget _buildProductTile(GroupedInventoryResponse product, AppLocalizations l10n) {
    final hasLotsWithoutDate = product.lots.any((l) => l.expirationDate == null);
    final nextExpDate = product.nextExpirationDate;
    final nextLot = _lotForNextExpiration(product);
    final daysUntil = nextLot?.daysUntilExpiration;
    final expiryColor = ExpiryStatusChip.colorFor(
      hasDate: nextExpDate != null,
      daysUntil: daysUntil,
    );
    final locations = product.lots
        .where((l) => l.locationName != null && l.locationName!.isNotEmpty)
        .map((l) => l.locationName!)
        .toSet()
        .toList();
    final categoryLabel = _categoryLabelForKey(_categoryKey(product), l10n);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: daysUntil != null && daysUntil < 0 ? Colors.red.shade50 : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: expiryColor,
          child: Text(
            '${product.lotCount}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          product.productName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product.productBrand != null) Text('${product.productBrand}'),
            Text(
              categoryLabel,
              style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12),
            ),
            Text(l10n.unitsInLots(product.totalQuantity.toString(), product.lotCount)),
            if (locations.isNotEmpty)
              Text(
                '📍 ${locations.join(", ")}',
                style: const TextStyle(color: Colors.blue, fontSize: 12),
              ),
            if (nextExpDate != null) ...[
              const SizedBox(height: 4),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    '${l10n.nextExpiration}: $nextExpDate',
                    style: TextStyle(
                      color: expiryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                  if (daysUntil != null)
                    ExpiryStatusChip(
                      daysUntil: daysUntil,
                      hasDate: true,
                    ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 4),
              const ExpiryStatusChip(daysUntil: null, hasDate: false),
            ],
            if (hasLotsWithoutDate)
              Text(l10n.lotsWithoutDate, style: const TextStyle(color: Colors.orange)),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductLotsScreen(product: product),
            ),
          );
          if (mounted) {
            await _loadInventory();
          }
        },
      ),
    );
  }
}
