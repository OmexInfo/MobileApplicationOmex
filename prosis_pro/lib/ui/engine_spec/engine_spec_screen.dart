import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/app_services.dart';
import 'package:shimmer/shimmer.dart';
import 'package:prosis_pro/data/engine/custom_engines_models.dart';
import 'package:prosis_pro/data/engine/engine_search_models.dart';
import 'package:prosis_pro/data/engine/favorites_models.dart';
import 'package:prosis_pro/data/engine/recently_viewed_models.dart';
import 'package:prosis_pro/l10n/app_texts.dart';
import 'package:prosis_pro/routes/route_args.dart';
import 'package:prosis_pro/routes/app_routes.dart';
import 'package:prosis_pro/ui/engine_spec/spec_item_mobile.dart';

class EngineSpecScreen extends StatefulWidget {
  const EngineSpecScreen({Key? key, this.args}) : super(key: key);

  final EngineSpecSearchArgs? args;

  @override
  State<EngineSpecScreen> createState() => _EngineSpecScreenState();
}

class _EngineSpecScreenState extends State<EngineSpecScreen> {
  static const String _typeSearchResults = 'Search Results';
  static const String _typeRecentlyViewed = 'Recently Viewed';
  static const String _typeCustomEngine = 'Custom Engine Spec.';
  static const String _typeFavorites = 'My Favorite Engines';

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String selectedType = _typeRecentlyViewed;
  String searchQuery = '';
  bool _isSearching = false;
  String? _searchError;
  bool _isLoadingRecentlyViewed = false;
  String? _recentlyViewedError;
  bool _isLoadingFavorites = false;
  String? _favoritesError;
  bool _isLoadingCustomEngines = false;
  String? _customEnginesError;

  @override
  void initState() {
    super.initState();
    final args = widget.args;
    if (args != null) {
      selectedType = _typeSearchResults;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _performSearch(basicSearch: args.basicSearch);
      });
    } else {
      selectedType = _typeRecentlyViewed;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadRecentlyViewed();
      });
    }
  }

  final List<String> filterTypes = [
    _typeSearchResults,
    _typeRecentlyViewed,
    _typeCustomEngine,
    _typeFavorites,
  ];

  final Map<String, List<EngineSpec>> engineData = {
    _typeRecentlyViewed: [],
    _typeSearchResults: [],
    _typeCustomEngine: [],
    _typeFavorites: [],
  };

  Future<void> _loadRecentlyViewed() async {
    setState(() {
      _isLoadingRecentlyViewed = true;
      _recentlyViewedError = null;
    });
    try {
      final items = await AppServices.engineRepository.fetchRecentlyViewed();
      if (!mounted) return;
      setState(() {
        engineData[_typeRecentlyViewed] = items
            .map(EngineSpec.fromRecentlyViewedItem)
            .toList();
        _isLoadingRecentlyViewed = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _recentlyViewedError = e.toString();
        _isLoadingRecentlyViewed = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_recentlyViewedError ?? 'Load failed.')),
        );
      }
    }
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoadingFavorites = true;
      _favoritesError = null;
    });
    try {
      final items = await AppServices.engineRepository.fetchFavorites();
      if (!mounted) return;
      setState(() {
        engineData[_typeFavorites] = items
            .map(EngineSpec.fromFavoriteItem)
            .toList();
        _isLoadingFavorites = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _favoritesError = e.toString();
        _isLoadingFavorites = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_favoritesError ?? 'Load failed.')),
        );
      }
    }
  }

  Future<void> _loadCustomEngines() async {
    setState(() {
      _isLoadingCustomEngines = true;
      _customEnginesError = null;
    });
    try {
      final items = await AppServices.engineRepository.fetchCustomEngines();
      if (!mounted) return;
      setState(() {
        engineData[_typeCustomEngine] = items
            .map(EngineSpec.fromCustomEngineItem)
            .toList();
        _isLoadingCustomEngines = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _customEnginesError = e.toString();
        _isLoadingCustomEngines = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_customEnginesError ?? 'Load failed.')),
        );
      }
    }
  }

  bool get _isLoadingSelectedType {
    switch (selectedType) {
      case _typeSearchResults:
        return _isSearching;
      case _typeRecentlyViewed:
        return _isLoadingRecentlyViewed;
      case _typeFavorites:
        return _isLoadingFavorites;
      case _typeCustomEngine:
        return _isLoadingCustomEngines;
      default:
        return false;
    }
  }

  Future<void> _refreshCurrentTab() async {
    switch (selectedType) {
      case _typeRecentlyViewed:
        await _loadRecentlyViewed();
        break;
      case _typeFavorites:
        await _loadFavorites();
        break;
      case _typeCustomEngine:
        await _loadCustomEngines();
        break;
      case _typeSearchResults:
        final args = widget.args;
        if (args != null) {
          await _performSearch(basicSearch: args.basicSearch);
        } else if (searchQuery.trim().isNotEmpty) {
          await _performSearch();
        }
        break;
    }
  }

  Future<void> _performSearch({Map<String, dynamic>? basicSearch}) async {
    final query = searchQuery.trim();
    final hasArgsSearch = basicSearch != null;
    if (!hasArgsSearch && query.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(appText(context, 'Enter a make or model to search.')),
        ),
      );
      return;
    }
    setState(() {
      _isSearching = true;
      _searchError = null;
      selectedType = _typeSearchResults;
    });
    try {
      final items = await AppServices.engineRepository.searchEngines(
        basicSearch:
            basicSearch ??
            {
              'vehicleType': 'ALL',
              'make': query,
              'model': query,
              'year': '',
              'vin': '',
              'liter': '',
              'cid': '',
              'engineCode': '',
              'cylinder': '',
              'fuelType': '',
            },
        criteria: widget.args?.criteria,
        mode: widget.args?.mode ?? 'basic',
        castingNumber: widget.args?.castingNumber ?? '',
        castingType: widget.args?.castingType ?? '',
        castingCriteria: widget.args?.castingCriteria ?? '',
      );
      if (!mounted) return;
      setState(() {
        engineData[_typeSearchResults] = items
            .map(EngineSpec.fromSearchItem)
            .toList();
        selectedType = _typeSearchResults;
        _isSearching = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _searchError = e.toString();
        _isSearching = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_searchError ?? 'Search failed.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<EngineSpec> currentData = engineData[selectedType] ?? [];

    List<EngineSpec> filteredData = currentData.where((engine) {
      return engine.make.toLowerCase().contains(searchQuery.toLowerCase()) ||
          engine.model.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0063a5),
        elevation: 0,
        leading: IconButton(
          icon: FaIcon(
            FontAwesomeIcons.arrowLeft,
            color: Colors.white,
            size: 22,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          appText(context, 'Engine Specifications'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;

          return RefreshIndicator(
            color: const Color(0xFF1976D2),
            onRefresh: _refreshCurrentTab,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(isMobile ? 10 : 15),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Section
                    // Container(
                    //   padding: EdgeInsets.all(isMobile ? 10 : 15),
                    //   decoration: BoxDecoration(
                    //     gradient: const LinearGradient(
                    //       begin: Alignment.topLeft,
                    //       end: Alignment.bottomRight,
                    //       colors: [Color(0xFF1976D2), Color(0xFF1565C0)],
                    //     ),
                    //     borderRadius: BorderRadius.circular(5),
                    //     boxShadow: [
                    //       BoxShadow(
                    //         color: Colors.blue.withOpacity(0.3),
                    //         blurRadius: 15,
                    //         offset: const Offset(0, 5),
                    //       )
                    //     ],
                    //   ),
                    //   child: Row(
                    //     children: [
                    //       Container(
                    //         padding: EdgeInsets.all(isMobile ? 6 : 8),
                    //         decoration: BoxDecoration(
                    //           color: Colors.white.withOpacity(0.2),
                    //           borderRadius: BorderRadius.circular(5),
                    //         ),
                    //         child: Icon(
                    //           Icons.search,
                    //           size: isMobile ? 16 : 18,
                    //           color: Colors.white,
                    //         ),
                    //       ),
                    //       const SizedBox(width: 10),
                    //       Expanded(
                    //         child: Column(
                    //           crossAxisAlignment: CrossAxisAlignment.start,
                    //           children: [
                    //             Text(
                    //               'Engine Specifications',
                    //               style: TextStyle(
                    //                 color: Colors.white,
                    //                 fontSize: isMobile ? 15 : 16,
                    //                 fontWeight: FontWeight.bold,
                    //               ),
                    //             ),
                    //             const SizedBox(height: 2),
                    //             Text(
                    //               'Complete engine database',
                    //               style: TextStyle(
                    //                 color: Colors.white,
                    //                 fontSize: isMobile ? 10 : 11,
                    //                 fontWeight: FontWeight.w300,
                    //               ),
                    //             ),
                    //           ],
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    //
                    // const SizedBox(height: 14),
                    // Filter & Search Section
                    Container(
                      padding: EdgeInsets.all(isMobile ? 16 : 24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(
                          5,
                        ), // Slightly smaller border radius
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            value: selectedType,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide: BorderSide(
                                  color: Color(0xFF0063a5),
                                  width: 1,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                              hintText: appText(
                                context,
                                'Search by make or model...',
                              ),
                              hintStyle: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 14,
                              ),
                            ),
                            items: filterTypes.map((item) {
                              return DropdownMenuItem<String>(
                                value: item,
                                child: Text(
                                  appText(context, item),
                                  style: const TextStyle(fontSize: 14),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedType = value ?? _typeRecentlyViewed;
                                // Normalize legacy/singular variants from old state.
                                if (selectedType == 'Search result') {
                                  selectedType = _typeSearchResults;
                                } else if (selectedType ==
                                    'My favourite engines') {
                                  selectedType = _typeFavorites;
                                } else if (selectedType ==
                                    'Custom Engine Spec') {
                                  selectedType = _typeCustomEngine;
                                }
                                if (selectedType == _typeRecentlyViewed) {
                                  _loadRecentlyViewed();
                                } else if (selectedType == _typeFavorites) {
                                  _loadFavorites();
                                } else if (selectedType == _typeCustomEngine) {
                                  _loadCustomEngines();
                                }
                              });
                            },
                            isExpanded: true,
                            icon: const FaIcon(
                              FontAwesomeIcons.angleDown,
                              color: Colors.grey,
                              size: 22,
                            ),
                            menuMaxHeight: 300,
                            dropdownColor: Colors.white,
                          ),
                          const SizedBox(height: 16),
                          // Search Bar
                          TextField(
                            onChanged: (value) {
                              setState(() {
                                searchQuery = value;
                              });
                            },
                            onSubmitted: (_) => _performSearch(),
                            decoration: InputDecoration(
                              hintText: appText(
                                context,
                                'Search by make or model...',
                              ),
                              hintStyle: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 14,
                              ),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(14.0),
                                child: FaIcon(
                                  FontAwesomeIcons.magnifyingGlass,
                                  size: 18,
                                  color: Colors.grey,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide: BorderSide(
                                  color: Color(0xFF0063a5),
                                  width: 1,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                          ),
                          const SizedBox(height: 12),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '${filteredData.length}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF1976D2),
                                  ),
                                ),
                                TextSpan(
                                  text: ' ${appText(context, selectedType)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    if (_isSearching ||
                        _isLoadingRecentlyViewed ||
                        _isLoadingFavorites ||
                        _isLoadingCustomEngines)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: LinearProgressIndicator(minHeight: 3),
                      ),
                    if (_searchError != null ||
                        _recentlyViewedError != null ||
                        _favoritesError != null ||
                        _customEnginesError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _searchError ??
                              _recentlyViewedError ??
                              _favoritesError ??
                              _customEnginesError!,
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),

                    // Engine List
                    if (filteredData.isEmpty)
                      _isLoadingSelectedType
                          ? const _EngineSpecListShimmer()
                          : Center(
                              child: selectedType == _typeSearchResults
                                  ? Column(
                                      children: [
                                        SizedBox(height: isMobile ? 100 : 250),
                                        Image.asset(
                                          "assets/images/engine_not_found.png",
                                          height: isMobile ? 250 : 400,
                                        ),

                                        Text(
                                          appText(
                                            context,
                                            'Your Engine is Not Listed',
                                          ),
                                          style: TextStyle(
                                            fontSize: isMobile ? 21 : 25,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SizedBox(height: isMobile ? 100 : 225),
                                        Image.asset(
                                          "assets/images/engine_not_found.png",
                                          height: isMobile ? 250 : 400,
                                        ),
                                        Text(
                                          appText(context, 'No engines found'),
                                          style: TextStyle(
                                            fontSize: isMobile ? 21 : 25,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                            )
                    else if (isMobile)
                      Column(
                        children: filteredData.map((engine) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: EngineCardMobile(
                              engine: engine,
                              onFavoriteToggle: () {
                                setState(() {
                                  engine.isFavorite = !engine.isFavorite;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      )
                    else
                      Column(
                        children: filteredData.map((engine) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: EngineCardMobile(
                              engine: engine,
                              onFavoriteToggle: () {
                                setState(() {
                                  engine.isFavorite = !engine.isFavorite;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    // EngineTableView(
                    //   engines: filteredData,
                    //   onFavoriteToggle: (engine) {
                    //     setState(() {
                    //       engine.isFavorite = !engine.isFavorite;
                    //     });
                    //   },
                    // ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Skeleton list while engine spec data loads ([_EngineSpecCardShimmerTile] × 10).
class _EngineSpecListShimmer extends StatelessWidget {
  static const int _placeholderCount = 10;

  const _EngineSpecListShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      period: const Duration(milliseconds: 1200),
      child: Column(
        children: List.generate(
          _placeholderCount,
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: _EngineSpecCardShimmerTile(),
          ),
        ),
      ),
    );
  }
}

class _EngineSpecCardShimmerTile extends StatelessWidget {
  const _EngineSpecCardShimmerTile();

  static BoxDecoration _bone() {
    return BoxDecoration(
      color: Colors.grey.shade200,
      borderRadius: BorderRadius.circular(4),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 10, 15, 10),
            child: Row(
              children: [
                Expanded(child: Container(height: 14, decoration: _bone())),
                const SizedBox(width: 12),
                Container(
                  width: 52,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey[200]),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Container(height: 40, decoration: _bone())),
                    const SizedBox(width: 8),
                    Expanded(child: Container(height: 40, decoration: _bone())),
                    const SizedBox(width: 8),
                    Expanded(child: Container(height: 40, decoration: _bone())),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Expanded(child: Container(height: 40, decoration: _bone())),
                    const SizedBox(width: 8),
                    Expanded(child: Container(height: 40, decoration: _bone())),
                    const SizedBox(width: 8),
                    Expanded(child: Container(height: 40, decoration: _bone())),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EngineCardMobile extends StatelessWidget {
  final EngineSpec engine;
  final VoidCallback onFavoriteToggle;
  final bool icOnTap;

  /// When false, hides the note strip (e.g. details screen shows note elsewhere).
  final bool showNote;

  const EngineCardMobile({
    Key? key,
    required this.engine,
    required this.onFavoriteToggle,
    this.icOnTap = true,
    this.showNote = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (icOnTap) {
          Navigator.pushNamed(
            context,
            AppRoutes.enginespecdetails,
            arguments: EngineSpecDetailsArgs(
              engineId: engine.id,
              engineCode: engine.engineCode,
              title: '${engine.make} ${engine.model}'.trim(),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: engine.isHighlighted
                ? Colors.yellow[50]!
                : Colors.grey[300]!,
          ),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Header
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(5),
                ),
                border: Border(
                  bottom: BorderSide(color: Colors.grey[200]!, width: 1),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(15, 5, 15, 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          engine.make,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          engine.model != null && engine.model!.isNotEmpty
                              ? ' (${engine.model})'
                              : '',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: engine.fuelType == 'Gas'
                            ? Colors.red[700]!
                            : const Color(0xFF1976D2),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      engine.fuelType,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: engine.fuelType == 'Gas'
                            ? Colors.red[700]
                            : const Color(0xFF1976D2),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Card Body
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Primary Specs Row
                  Row(
                    children: [
                      Expanded(
                        child: SpecItemMobile(
                          'Year',
                          engine.year.isEmpty ? '-' : engine.year,
                        ),
                      ),
                      Container(
                        height: 10,
                        width: 2,
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SpecItemMobile(
                          'VIN',
                          engine.vin.isEmpty ? '-' : engine.vin,
                        ),
                      ),
                      Container(
                        height: 10,
                        width: 2,
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: SpecItemMobile('Liter', engine.liter)),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: SpecItemMobile('CID', engine.cid)),
                      Container(
                        height: 10,
                        width: 2,
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SpecItemMobile(
                          'CYL',
                          engine.cyl.isEmpty ? '-' : engine.cyl,
                        ),
                      ),
                      Container(
                        height: 10,
                        width: 2,
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SpecItemMobile(
                          'Code',
                          engine.engineCode.isEmpty ? '-' : engine.engineCode,
                        ),
                      ),
                    ],
                  ),
                  // Note Section
                  if (showNote && engine.note.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Note : ',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1976D2),
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            engine.note,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[800],
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],

                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //   children: [
                  //     GestureDetector(
                  //       onTap: () {
                  //         showDetailBottomSheet(context);
                  //       },
                  //       child: Row(
                  //         children: [
                  //           Icon(Icons.info_outline, size: 16, color: const Color(0xFF1976D2)),
                  //           const SizedBox(width: 4),
                  //           const Text(
                  //             'View Details',
                  //             style: TextStyle(
                  //               fontSize: 11,
                  //               fontWeight: FontWeight.w600,
                  //               color: Color(0xFF1976D2),
                  //             ),
                  //           ),
                  //         ],
                  //       ),
                  //     ),
                  //     Row(
                  //       children: [
                  //         // InkWell(
                  //         //   onTap: () {},
                  //         //   borderRadius: BorderRadius.circular(5),
                  //         //   child: const Padding(
                  //         //     padding: EdgeInsets.all(8.0),
                  //         //     child: Icon(Icons.edit_outlined, size: 18),
                  //         //   ),
                  //         // ),
                  //         // InkWell(
                  //         //   onTap: onFavoriteToggle,
                  //         //   borderRadius: BorderRadius.circular(5),
                  //         //   child: Padding(
                  //         //     padding: const EdgeInsets.all(8.0),
                  //         //     child: Icon(
                  //         //       engine.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                  //         //       size: 18,
                  //         //       color: engine.isFavorite ? Colors.red[600] : Colors.grey[600],
                  //         //     ),
                  //         //   ),
                  //         // ),
                  //       ],
                  //     ),
                  //   ],
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // void showDetailBottomSheet(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (context) => Container(
  //       decoration: const BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.vertical(top: Radius.circular(5)),
  //       ),
  //       child: DraggableScrollableSheet(
  //         expand: false,
  //         initialChildSize: 0.7,
  //         minChildSize: 0.5,
  //         maxChildSize: 0.95,
  //         builder: (context, scrollController) => SingleChildScrollView(
  //           controller: scrollController,
  //           child: Padding(
  //             padding: const EdgeInsets.all(16),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Center(
  //                   child: Container(
  //                     height: 4,
  //                     width: 40,
  //                     decoration: BoxDecoration(
  //                       color: Colors.grey[300],
  //                       borderRadius: BorderRadius.circular(2),
  //                     ),
  //                   ),
  //                 ),
  //                 const SizedBox(height: 16),
  //                 Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Text(
  //                           engine.make,
  //                           style: const TextStyle(
  //                             fontSize: 18,
  //                             fontWeight: FontWeight.bold,
  //                             color: Colors.black87,
  //                           ),
  //                         ),
  //                         const SizedBox(height: 4),
  //                         Text(
  //                           engine.model,
  //                           style: TextStyle(
  //                             fontSize: 14,
  //                             color: Colors.grey[600],
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                     Container(
  //                       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  //                       decoration: BoxDecoration(
  //                         color: engine.fuelType == 'Gas'
  //                             ? Colors.red[100]
  //                             : const Color(0xFF1976D2).withOpacity(0.1),
  //                         borderRadius: BorderRadius.circular(5),
  //                       ),
  //                       child: Text(
  //                         engine.fuelType,
  //                         style: TextStyle(
  //                           fontSize: 12,
  //                           fontWeight: FontWeight.bold,
  //                           color: engine.fuelType == 'Gas'
  //                               ? Colors.red[700]
  //                               : const Color(0xFF1976D2),
  //                         ),
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 Divider(),
  //                 Text(
  //                   'Engine Specifications',
  //                   style: TextStyle(
  //                     fontSize: 14,
  //                     fontWeight: FontWeight.bold,
  //                     color: Colors.grey[800],
  //                     letterSpacing: 0.5,
  //                   ),
  //                 ),
  //                 Divider(),
  //                 _DetailRow('ID', engine.id.toString()),
  //                 _DetailRow('Make', engine.make),
  //                 _DetailRow('Model', engine.model),
  //                 _DetailRow('Year', engine.year.isEmpty ? '-' : engine.year),
  //                 _DetailRow('VIN', engine.vin.isEmpty ? '-' : engine.vin),
  //                 _DetailRow('Liter', engine.liter),
  //                 _DetailRow('CID', engine.cid),
  //                 _DetailRow('Engine Code', engine.engineCode.isEmpty ? '-' : engine.engineCode),
  //                 _DetailRow('Cylinders', engine.cyl.isEmpty ? '-' : engine.cyl),
  //                 _DetailRow('Fuel Type', engine.fuelType),
  //                 if (engine.note.isNotEmpty) ...[
  //                   const SizedBox(height: 8),
  //                   Container(
  //                     width: double.infinity,
  //                     padding: const EdgeInsets.all(10),
  //                     decoration: BoxDecoration(
  //                       color: const Color(0xFF1976D2).withOpacity(0.1),
  //                       border: Border.all(
  //                         color: const Color(0xFF1976D2).withOpacity(0.3),
  //                         width: 1,
  //                       ),
  //                       borderRadius: BorderRadius.circular(5),
  //                     ),
  //                     child: Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Text(
  //                           'Note',
  //                           style: TextStyle(
  //                             fontSize: 12,
  //                             fontWeight: FontWeight.bold,
  //                             color: const Color(0xFF1976D2),
  //                           ),
  //                         ),
  //                         const SizedBox(height: 6),
  //                         Text(
  //                           engine.note,
  //                           style: TextStyle(
  //                             fontSize: 13,
  //                             color: Colors.grey[800],
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                 ],
  //                 const SizedBox(height: 20),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1976D2),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileSpecChip extends StatelessWidget {
  final String label;
  final String value;

  const _MobileSpecChip(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.grey[300]!, width: 0.5),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.bold,
              color: Colors.grey[500],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1976D2),
            ),
          ),
        ],
      ),
    );
  }
}

class EngineTableView extends StatelessWidget {
  final List<EngineSpec> engines;
  final Function(EngineSpec) onFavoriteToggle;

  const EngineTableView({
    Key? key,
    required this.engines,
    required this.onFavoriteToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: DataTable(
          columnSpacing: 30,
          horizontalMargin: 30,
          dataRowHeight: 50,
          headingRowHeight: 45,
          headingRowColor: MaterialStateProperty.all(
            const Color(0xFF1976D2).withOpacity(0.08),
          ),
          columns: [
            DataColumn(label: _TableHeader('MAKE')),
            DataColumn(label: _TableHeader('MODEL')),
            DataColumn(label: _TableHeader('YEAR')),
            DataColumn(label: _TableHeader('VIN')),
            DataColumn(label: _TableHeader('LITER')),
            DataColumn(label: _TableHeader('CID')),
            DataColumn(label: _TableHeader('ENGINE CODE')),
            DataColumn(label: _TableHeader('CYL')),
            DataColumn(label: _TableHeader('FUEL TYPE')),
            DataColumn(label: _TableHeader('NOTE')),
            DataColumn(label: _TableHeader('INTFR')),
            DataColumn(label: _TableHeader('')),
          ],
          rows: engines
              .map(
                (engine) => DataRow(
                  color: MaterialStateProperty.all(
                    engine.isHighlighted
                        ? Colors.yellow[100]
                        : Colors.transparent,
                  ),
                  cells: [
                    DataCell(
                      Text(
                        engine.make,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        engine.model,
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                      ),
                    ),
                    DataCell(
                      Text(
                        engine.year,
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                      ),
                    ),
                    DataCell(
                      Text(
                        engine.vin,
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                      ),
                    ),
                    DataCell(
                      Text(
                        engine.liter,
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                      ),
                    ),
                    DataCell(
                      Text(
                        engine.cid,
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                      ),
                    ),
                    DataCell(
                      Text(
                        engine.engineCode,
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                      ),
                    ),
                    DataCell(
                      Text(
                        engine.cyl,
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                      ),
                    ),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: engine.fuelType == 'Gas'
                              ? Colors.red[100]
                              : const Color(0xFF1976D2).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          engine.fuelType,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: engine.fuelType == 'Gas'
                                ? Colors.red[700]
                                : const Color(0xFF1976D2),
                          ),
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        engine.note,
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DataCell(
                      Text(
                        engine.intfr,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1976D2),
                        ),
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            icon: const FaIcon(FontAwesomeIcons.pen, size: 14),
                            onPressed: () {},
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 24,
                              minHeight: 24,
                            ),
                          ),
                          IconButton(
                            icon: FaIcon(
                              engine.isFavorite
                                  ? FontAwesomeIcons.solidStar
                                  : FontAwesomeIcons.star,
                              size: 14,
                              color: engine.isFavorite
                                  ? Colors.red[600]
                                  : Colors.grey[600],
                            ),
                            onPressed: () => onFavoriteToggle(engine),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 24,
                              minHeight: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final String text;

  const _TableHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1976D2),
        letterSpacing: 0.3,
      ),
    );
  }
}

class EngineSpec {
  int id;
  final String make;
  final String model;
  final String year;
  final String vin;
  final String liter;
  final String cid;
  final String engineCode;
  final String cyl;
  final String fuelType;
  final String note;
  final String intfr;
  bool isFavorite;
  bool isHighlighted;

  EngineSpec({
    this.id = 0,
    required this.make,
    required this.model,
    required this.year,
    required this.vin,
    required this.liter,
    required this.cid,
    required this.engineCode,
    required this.cyl,
    required this.fuelType,
    required this.note,
    required this.intfr,
    this.isFavorite = false,
    this.isHighlighted = false,
  });

  factory EngineSpec.fromSearchItem(EngineSearchItem item) {
    return EngineSpec(
      id: item.engineId ?? 0,
      make: item.make ?? '',
      model: item.model ?? '',
      year: item.year ?? _formatYearRange(item.fromYear, item.toYear),
      vin: item.vinCode ?? '',
      liter: item.liter?.toString() ?? '',
      cid: item.cid?.toString() ?? '',
      engineCode: item.engineModelNumber ?? '',
      cyl: item.cylinder ?? '',
      fuelType: item.fuel ?? '',
      note: item.comment ?? '',
      intfr: item.interference ?? '',
      isFavorite: (item.isFavorite ?? 0) == 1,
    );
  }

  factory EngineSpec.fromRecentlyViewedItem(RecentlyViewedItem item) {
    return EngineSpec(
      id: item.engineId ?? 0,
      make: item.make ?? '',
      model: item.model ?? '',
      year: item.year ?? _formatYearRange(item.fromYear, item.toYear),
      vin: item.vinCode ?? '',
      liter: item.liter?.toString() ?? '',
      cid: item.cid?.toString() ?? '',
      engineCode: item.engineModelNumber ?? '',
      cyl: item.cylinder ?? '',
      fuelType: item.fuel ?? '',
      note: item.comment ?? '',
      intfr: item.interference ?? '',
      isFavorite: (item.isFavorite ?? 0) == 1,
    );
  }

  factory EngineSpec.fromFavoriteItem(FavoriteItem item) {
    return EngineSpec(
      id: item.engineId ?? 0,
      make: item.make ?? '',
      model: item.model ?? '',
      year: item.year ?? _formatYearRange(item.fromYear, item.toYear),
      vin: item.vinCode ?? '',
      liter: item.liter?.toString() ?? '',
      cid: item.cid?.toString() ?? '',
      engineCode: item.engineModelNumber ?? '',
      cyl: item.cylinder ?? '',
      fuelType: item.fuel ?? '',
      note: item.comment ?? '',
      intfr: item.interference ?? '',
      isFavorite: (item.isFavorite ?? 0) == 1,
    );
  }

  factory EngineSpec.fromCustomEngineItem(CustomEngineItem item) {
    return EngineSpec(
      id: item.engineId ?? 0,
      make: item.make ?? '',
      model: item.model ?? '',
      year: item.year ?? _formatYearRange(item.fromYear, item.toYear),
      vin: item.vinCode ?? '',
      liter: item.liter?.toString() ?? '',
      cid: item.cid?.toString() ?? '',
      engineCode: item.engineModelNumber ?? '',
      cyl: item.cylinder ?? '',
      fuelType: item.fuel ?? '',
      note: item.comment ?? '',
      intfr: item.interference ?? '',
      isFavorite: (item.isFavorite ?? 0) == 1,
    );
  }

  static String _formatYearRange(int? fromYear, int? toYear) {
    if (fromYear == null && toYear == null) return '';
    if (fromYear != null && toYear != null) {
      return '$fromYear-$toYear';
    }
    return fromYear?.toString() ?? toYear?.toString() ?? '';
  }
}
