import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const CampusFindApp());
}

class CampusFindApp extends StatelessWidget {
  const CampusFindApp({super.key});

  static const navy = Color(0xFF16345C);
  static const blue = Color(0xFF2674D9);
  static const background = Color(0xFFF4F7FC);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusFind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          primary: blue,
          surface: Colors.white,
        ),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

enum ListingType { lost, found }

class CampusItem {
  const CampusItem({
    required this.name,
    required this.category,
    required this.type,
    required this.location,
    required this.time,
    required this.icon,
    required this.tint,
    this.photoBytes,
  });

  final String name;
  final String category;
  final ListingType type;
  final String location;
  final String time;
  final IconData icon;
  final Color tint;
  final Uint8List? photoBytes;
}

class StudentProfile {
  const StudentProfile({
    required this.name,
    required this.email,
    required this.department,
  });

  final String name;
  final String email;
  final String department;
}

const itemCategories = [
  'ID cards',
  'Wallets',
  'Bags',
  'Books',
  'Mobile phones',
  'Keys',
  'Watches',
];

const collegeLocations = [
  'Library',
  'Classroom',
  'Playground',
  'Parking area',
];

const categoryIcons = {
  'ID cards': Icons.badge_rounded,
  'Wallets': Icons.account_balance_wallet_rounded,
  'Bags': Icons.backpack_rounded,
  'Books': Icons.menu_book_rounded,
  'Mobile phones': Icons.smartphone_rounded,
  'Keys': Icons.key_rounded,
  'Watches': Icons.watch_rounded,
};

const campusItems = [
  CampusItem(
    name: 'Campus ID card',
    category: 'ID cards',
    type: ListingType.lost,
    location: 'Main Library',
    time: 'Today, 10:30 AM',
    icon: Icons.badge_rounded,
    tint: Color(0xFFE5F6F1),
  ),
  CampusItem(
    name: 'Brown leather wallet',
    category: 'Wallets',
    type: ListingType.found,
    location: 'Student Centre',
    time: 'Today, 9:15 AM',
    icon: Icons.account_balance_wallet_rounded,
    tint: Color(0xFFFFF2DF),
  ),
  CampusItem(
    name: 'Black backpack',
    category: 'Bags',
    type: ListingType.lost,
    location: 'Science Building',
    time: 'Today, 8:45 AM',
    icon: Icons.backpack_rounded,
    tint: Color(0xFFE7F1FF),
  ),
  CampusItem(
    name: 'Green notebook',
    category: 'Books',
    type: ListingType.found,
    location: 'Arts Building',
    time: 'Yesterday, 4:40 PM',
    icon: Icons.menu_book_rounded,
    tint: Color(0xFFECEBFF),
  ),
  CampusItem(
    name: 'Mobile phone',
    category: 'Mobile phones',
    type: ListingType.lost,
    location: 'Lecture Hall B',
    time: 'Yesterday, 2:20 PM',
    icon: Icons.smartphone_rounded,
    tint: Color(0xFFE7F1FF),
  ),
  CampusItem(
    name: 'Key ring with red tag',
    category: 'Keys',
    type: ListingType.found,
    location: 'Campus Cafe',
    time: 'Yesterday, 11:05 AM',
    icon: Icons.key_rounded,
    tint: Color(0xFFFFF2DF),
  ),
  CampusItem(
    name: 'Silver wristwatch',
    category: 'Watches',
    type: ListingType.lost,
    location: 'Sports Centre',
    time: 'Monday, 3:15 PM',
    icon: Icons.watch_rounded,
    tint: Color(0xFFE5F6F1),
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<CampusItem> items = List.of(campusItems);
  String searchQuery = '';
  String selectedFilter = 'All items';
  String selectedCategory = 'All categories';
  int selectedTab = 0;
  final Set<String> savedItems = {};
  final Set<CampusItem> returnedItems = {};
  final List<CampusItem> myReports = [];
  final TextEditingController searchController = TextEditingController();
  String studentName = '';
  String studentEmail = '';
  String studentDepartment = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<CampusItem> get visibleItems {
    return items.where((item) {
      final matchesName = item.name.toLowerCase().contains(
            searchQuery.trim().toLowerCase(),
          );
      final matchesFilter = selectedFilter == 'All items' ||
          (selectedFilter == 'Lost' && item.type == ListingType.lost) ||
          (selectedFilter == 'Found' && item.type == ListingType.found);
      final matchesCategory = selectedCategory == 'All categories' ||
          item.category == selectedCategory;
      return matchesName && matchesFilter && matchesCategory;
    }).toList();
  }

  void _addReport(CampusItem item) {
    setState(() {
      items.insert(0, item);
      myReports.insert(0, item);
      selectedTab = 0;
      searchQuery = '';
      searchController.clear();
      selectedFilter = 'All items';
      selectedCategory = 'All categories';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'New ${item.type == ListingType.lost ? 'lost' : 'found'} item added: ${item.name}',
        ),
      ),
    );
  }

  void _selectTab(int index) {
    setState(() => selectedTab = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey(selectedTab),
          child: _buildSelectedPage(),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: _selectTab,
        animationDuration: const Duration(milliseconds: 220),
        backgroundColor: Colors.white,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_box_outlined),
            selectedIcon: Icon(Icons.add_box_rounded),
            label: 'Report',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedPage() {
    switch (selectedTab) {
      case 1:
        return _buildBrowsePage(searchMode: true);
      case 2:
        return ReportItemPage(
          onSubmit: _addReport,
          onBack: () => _selectTab(0),
        );
      case 3:
        return ProfilePage(
          name: studentName,
          email: studentEmail,
          department: studentDepartment,
          reports: List.unmodifiable(myReports),
          returnedItems: Set.unmodifiable(returnedItems),
          onBack: () => _selectTab(0),
          onSave: (profile) {
            setState(() {
              studentName = profile.name;
              studentEmail = profile.email;
              studentDepartment = profile.department;
            });
          },
        );
      default:
        return _buildBrowsePage();
    }
  }

  Widget _buildBrowsePage({bool searchMode = false}) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (searchMode) ...[
                      const Text(
                        'Search listings',
                        style: TextStyle(
                          color: CampusFindApp.navy,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Find lost and found items around campus.',
                        style: TextStyle(
                          color: CampusFindApp.navy.withOpacity(0.62),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 22),
                    ] else ...[
                      _buildHeader(),
                      const SizedBox(height: 34),
                      _buildWelcome(),
                      const SizedBox(height: 22),
                    ],
                    _buildSearchField(autofocus: searchMode),
                    const SizedBox(height: 24),
                    _buildCategories(),
                    const SizedBox(height: 20),
                    _buildFilters(),
                    const SizedBox(height: 30),
                    _buildListingsHeader(),
                    const SizedBox(height: 14),
                    if (visibleItems.isEmpty)
                      _buildEmptyState()
                    else
                      ...visibleItems.map(_buildItemCard),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: CampusFindApp.blue,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.travel_explore_rounded,
            color: Colors.white,
            size: 25,
          ),
        ),
        const SizedBox(width: 11),
        const Text(
          'CampusFind',
          style: TextStyle(
            color: CampusFindApp.navy,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Student profile',
          onPressed: () => _selectTab(3),
          icon: const Icon(Icons.person_outline_rounded),
          color: CampusFindApp.navy,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            fixedSize: const Size(42, 42),
            side: const BorderSide(color: Color(0xFFE5EBF3)),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            Icon(Icons.location_on_rounded, size: 16, color: CampusFindApp.blue),
            SizedBox(width: 4),
            Text(
              'YOUR CAMPUS COMMUNITY',
              style: TextStyle(
                color: CampusFindApp.blue,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'Lost something?\nLet’s find it.',
          style: TextStyle(
            color: CampusFindApp.navy,
            fontSize: 34,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'Search campus listings or help someone find their item.',
          style: TextStyle(
            color: CampusFindApp.navy.withOpacity(0.62),
            fontSize: 14,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField({bool autofocus = false}) {
    return TextField(
      autofocus: autofocus,
      onChanged: (value) => setState(() => searchQuery = value),
      controller: searchController,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search items by name',
        hintStyle: TextStyle(color: CampusFindApp.navy.withOpacity(0.45)),
        prefixIcon: const Icon(Icons.search_rounded, color: CampusFindApp.blue),
        suffixIcon: searchQuery.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  searchController.clear();
                  setState(() => searchQuery = '');
                },
                icon: const Icon(Icons.close_rounded),
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5EBF3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CampusFindApp.blue, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    const filters = ['All items', 'Lost', 'Found'];
    return Wrap(
      spacing: 9,
      children: filters.map((filter) {
        final selected = filter == selectedFilter;
        return ChoiceChip(
          label: Text(filter),
          selected: selected,
          showCheckmark: false,
          onSelected: (_) => setState(() => selectedFilter = filter),
          labelStyle: TextStyle(
            color: selected ? Colors.white : CampusFindApp.navy,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
          selectedColor: CampusFindApp.blue,
          backgroundColor: Colors.white,
          side: BorderSide(
            color: selected ? CampusFindApp.blue : const Color(0xFFE5EBF3),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        );
      }).toList(),
    );
  }

  Widget _buildCategories() {
    final categories = ['All categories', ...itemCategories];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Browse categories',
          style: TextStyle(
            color: CampusFindApp.navy,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 11),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((category) {
              final selected = category == selectedCategory;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  avatar: categoryIcons.containsKey(category)
                      ? Icon(
                          categoryIcons[category],
                          size: 16,
                          color: selected ? Colors.white : CampusFindApp.blue,
                        )
                      : null,
                  label: Text(category),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) =>
                      setState(() => selectedCategory = category),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : CampusFindApp.navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  selectedColor: CampusFindApp.blue,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: selected
                        ? CampusFindApp.blue
                        : const Color(0xFFE5EBF3),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 5,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildListingsHeader() {
    return Row(
      children: [
        const Text(
          'Recent listings',
          style: TextStyle(
            color: CampusFindApp.navy,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const Spacer(),
        Text(
          '${visibleItems.length} ${visibleItems.length == 1 ? 'item' : 'items'}',
          style: TextStyle(
            color: CampusFindApp.navy.withOpacity(0.55),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildItemCard(CampusItem item) {
    final isLost = item.type == ListingType.lost;
    final isSaved = savedItems.contains(item.name);
    final isReturned = returnedItems.contains(item);
    final statusColor = isReturned || !isLost
        ? const Color(0xFF16836D)
        : const Color(0xFFBC6B15);
    final statusBackground = isReturned || !isLost
        ? const Color(0xFFE4F6F0)
        : const Color(0xFFFFF2DF);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EDF4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080D2B50),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: item.tint,
              borderRadius: BorderRadius.circular(15),
            ),
            child: item.photoBytes == null
                ? Icon(item.icon, color: CampusFindApp.blue, size: 27)
                : ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.memory(
                      item.photoBytes!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: CampusFindApp.navy,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isReturned
                            ? 'RETURNED'
                            : isLost
                                ? 'LOST'
                                : 'FOUND',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 14,
                      color: CampusFindApp.navy.withOpacity(0.52),
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        item.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: CampusFindApp.navy.withOpacity(0.64),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  item.time,
                  style: TextStyle(
                    color: CampusFindApp.navy.withOpacity(0.44),
                    fontSize: 11,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      if (isReturned) {
                        returnedItems.remove(item);
                      } else {
                        returnedItems.add(item);
                      }
                    });
                  },
                  icon: Icon(
                    isReturned
                        ? Icons.undo_rounded
                        : Icons.assignment_return_outlined,
                    size: 15,
                  ),
                  label: Text(isReturned ? 'Undo return' : 'Mark returned'),
                  style: TextButton.styleFrom(
                    foregroundColor: CampusFindApp.blue,
                    minimumSize: const Size(0, 30),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: isSaved ? 'Remove from saved items' : 'Save item',
            onPressed: () {
              setState(() {
                if (isSaved) {
                  savedItems.remove(item.name);
                } else {
                  savedItems.add(item.name);
                }
              });
            },
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: isSaved ? CampusFindApp.blue : const Color(0xFF8290A3),
              size: 21,
            ),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EDF4)),
      ),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: Color(0xFFE7F1FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: CampusFindApp.blue,
              size: 27,
            ),
          ),
          const SizedBox(height: 13),
          const Text(
            'No matching items',
            style: TextStyle(
              color: CampusFindApp.navy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Try another name or switch the filter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: CampusFindApp.navy.withOpacity(0.58),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class ReportItemPage extends StatefulWidget {
  const ReportItemPage({
    required this.onSubmit,
    required this.onBack,
    super.key,
  });

  final ValueChanged<CampusItem> onSubmit;
  final VoidCallback onBack;

  @override
  State<ReportItemPage> createState() => _ReportItemPageState();
}

class _ReportItemPageState extends State<ReportItemPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _imagePicker = ImagePicker();
  ListingType _type = ListingType.lost;
  String _category = itemCategories.first;
  String? _selectedCollegeLocation;
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  Uint8List? _photoBytes;
  bool _isPickingPhoto = false;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    setState(() => _isPickingPhoto = true);
    try {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (photo == null) return;

      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      setState(() => _photoBytes = bytes);
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open your photo gallery.')),
      );
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo selection is unavailable here.')),
      );
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  void _submitReport() {
    if (!_formKey.currentState!.validate()) return;

    final localizations = MaterialLocalizations.of(context);
    final item = CampusItem(
      name: _nameController.text.trim(),
      category: _category,
      type: _type,
      location: _locationController.text.trim(),
      time:
          '${localizations.formatMediumDate(_date)}, ${localizations.formatTimeOfDay(_time)}',
      icon: categoryIcons[_category] ?? Icons.inventory_2_rounded,
      tint: const Color(0xFFE7F1FF),
      photoBytes: _photoBytes,
    );
    widget.onSubmit(item);
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (selectedDate == null || !mounted) return;
    setState(() => _date = selectedDate);
  }

  Future<void> _selectTime() async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (selectedTime == null || !mounted) return;
    setState(() => _time = selectedTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to home',
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Report an item',
          style: TextStyle(
            color: CampusFindApp.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: CampusFindApp.background,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
                children: [
                  const Text(
                    'Help reunite an item with its owner.',
                    style: TextStyle(color: CampusFindApp.navy, fontSize: 15),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Is it lost or found?',
                    style: TextStyle(
                      color: CampusFindApp.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    children: ListingType.values.map((type) {
                      final selected = type == _type;
                      final label = type == ListingType.lost ? 'Lost' : 'Found';
                      return ChoiceChip(
                        label: Text(label),
                        avatar: Icon(
                          type == ListingType.lost
                              ? Icons.search_rounded
                              : Icons.volunteer_activism_outlined,
                          size: 17,
                          color: selected ? Colors.white : CampusFindApp.blue,
                        ),
                        selected: selected,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _type = type),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : CampusFindApp.navy,
                          fontWeight: FontWeight.w700,
                        ),
                        selectedColor: CampusFindApp.blue,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: selected
                              ? CampusFindApp.blue
                              : const Color(0xFFE5EBF3),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: _inputDecoration(
                      label: 'Item name',
                      hint: 'e.g. Black backpack',
                      icon: Icons.label_outline_rounded,
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter an item name'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: _category,
                    decoration: _inputDecoration(
                      label: 'Category',
                      icon: Icons.category_outlined,
                    ),
                    items: itemCategories
                        .map((category) => DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'College location',
                    style: TextStyle(
                      color: CampusFindApp.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: collegeLocations.map((location) {
                      final selected = location == _selectedCollegeLocation;
                      return ChoiceChip(
                        label: Text(location),
                        selected: selected,
                        showCheckmark: false,
                        onSelected: (_) {
                          setState(() {
                            _selectedCollegeLocation = location;
                            _locationController.text = location;
                          });
                        },
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : CampusFindApp.navy,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        selectedColor: CampusFindApp.blue,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: selected
                              ? CampusFindApp.blue
                              : const Color(0xFFE5EBF3),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _locationController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _inputDecoration(
                      label: 'Location details',
                      hint: 'Choose above or enter a room/floor',
                      icon: Icons.place_outlined,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _selectedCollegeLocation =
                            collegeLocations.contains(value.trim())
                                ? value.trim()
                                : null;
                      });
                    },
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter where it was lost or found'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'When was it ${_type == ListingType.lost ? 'lost' : 'found'}?',
                    style: const TextStyle(
                      color: CampusFindApp.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateTimeField(
                          label: 'Date',
                          value: MaterialLocalizations.of(context)
                              .formatMediumDate(_date),
                          icon: Icons.calendar_today_rounded,
                          onTap: _selectDate,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDateTimeField(
                          label: 'Time',
                          value: MaterialLocalizations.of(context)
                              .formatTimeOfDay(_time),
                          icon: Icons.schedule_rounded,
                          onTap: _selectTime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Photo (optional)',
                    style: TextStyle(
                      color: CampusFindApp.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_photoBytes != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.memory(
                        _photoBytes!,
                        height: 190,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      height: 130,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5EBF3)),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              color: CampusFindApp.blue,
                              size: 30,
                            ),
                            SizedBox(height: 6),
                            Text('Add a photo from your gallery'),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _isPickingPhoto ? null : _pickPhoto,
                    icon: _isPickingPhoto
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(_photoBytes == null
                            ? Icons.photo_library_outlined
                            : Icons.edit_outlined),
                    label: Text(
                      _isPickingPhoto
                          ? 'Opening gallery...'
                          : _photoBytes == null
                              ? 'Choose photo'
                              : 'Change photo',
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _submitReport,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Post listing'),
                    style: FilledButton.styleFrom(
                      backgroundColor: CampusFindApp.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildDateTimeField({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: InputDecorator(
        decoration: _inputDecoration(label: label, icon: icon),
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: CampusFindApp.navy),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: CampusFindApp.blue),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5EBF3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5EBF3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: CampusFindApp.blue, width: 1.5),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    required this.name,
    required this.email,
    required this.department,
    required this.reports,
    required this.returnedItems,
    required this.onBack,
    required this.onSave,
    super.key,
  });

  final String name;
  final String email;
  final String department;
  final List<CampusItem> reports;
  final Set<CampusItem> returnedItems;
  final VoidCallback onBack;
  final ValueChanged<StudentProfile> onSave;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}
class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _departmentController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _departmentController = TextEditingController(text: widget.department);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSave(
      StudentProfile(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        department: _departmentController.text.trim(),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved for this session.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to home',
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Student profile',
          style: TextStyle(
            color: CampusFindApp.navy,
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: CampusFindApp.background,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE5EBF3)),
                  ),
                  child: const Row(
                    children: [
                      CircleAvatar(
                        radius: 27,
                        backgroundColor: Color(0xFFE7F1FF),
                        child: Icon(
                          Icons.person_rounded,
                          color: CampusFindApp.blue,
                          size: 28,
                        ),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your campus profile',
                              style: TextStyle(
                                color: CampusFindApp.navy,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Add your details so students know who to contact.',
                              style: TextStyle(
                                color: Color(0xFF65758B),
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Student details',
                  style: TextStyle(
                    color: CampusFindApp.navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _profileInputDecoration(
                          label: 'Name',
                          icon: Icons.person_outline_rounded,
                        ),
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Enter your name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _profileInputDecoration(
                          label: 'Email',
                          icon: Icons.email_outlined,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter your email';
                          }
                          if (!value.contains('@')) return 'Enter a valid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _departmentController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _profileInputDecoration(
                          label: 'Department',
                          icon: Icons.school_outlined,
                        ),
                        validator: (value) => value == null || value.trim().isEmpty
                            ? 'Enter your department'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _saveProfile,
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Save profile'),
                          style: FilledButton.styleFrom(
                            backgroundColor: CampusFindApp.blue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'My submitted reports',
                        style: TextStyle(
                          color: CampusFindApp.navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${widget.reports.length}',
                      style: const TextStyle(
                        color: CampusFindApp.blue,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (widget.reports.isEmpty)
                  _buildEmptyReports()
                else
                  ...widget.reports.map(_buildReportCard),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportCard(CampusItem item) {
    final isLost = item.type == ListingType.lost;
    final isReturned = widget.returnedItems.contains(item);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBF3)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: item.tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: item.photoBytes == null
                ? Icon(item.icon, color: CampusFindApp.blue)
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      item.photoBytes!,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: CampusFindApp.navy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.category} | ${item.location}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF65758B),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.time,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF8290A3),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isReturned
                ? 'RETURNED'
                : isLost
                    ? 'LOST'
                    : 'FOUND',
            style: TextStyle(
              color: isReturned || !isLost
                  ? const Color(0xFF16836D)
                  : const Color(0xFFBC6B15),
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyReports() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBF3)),
      ),
      child: const Column(
        children: [
          Icon(Icons.inbox_outlined, color: CampusFindApp.blue, size: 30),
          SizedBox(height: 8),
          Text(
            'No reports yet',
            style: TextStyle(
              color: CampusFindApp.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Items you report will show up here.',
            style: TextStyle(color: Color(0xFF65758B), fontSize: 12),
          ),
        ],
      ),
    );
  }

  InputDecoration _profileInputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: CampusFindApp.blue),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5EBF3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5EBF3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: CampusFindApp.blue, width: 1.5),
      ),
    );
  }
}
