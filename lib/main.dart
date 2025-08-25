import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سامانه آگهی و فروشگاه',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Vazir',
      ),
      home: MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    AdRegistrationScreen(),
    ExistingAdsScreen(),
    ClothingStoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle),
            label: 'ثبت آگهی',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'آگهی های موجود',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'فروشگاه لباس',
          ),
        ],
      ),
    );
  }
}

class AdRegistrationScreen extends StatefulWidget {
  @override
  _AdRegistrationScreenState createState() => _AdRegistrationScreenState();
}

class _AdRegistrationScreenState extends State<AdRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String? _selectedCategory;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  final List<String> _categories = [
    'فروشگاهی', 'خدماتی', 'املاک', 'وسایل نقلیه', 'لوازم الکترونیکی',
    'مربوط به خانه', 'شخصی', 'استخدام', 'رویدادها', 'تفریحات',
    'آموزشی', 'کسب و کار', 'کشاورزی', 'دام و طیور', 'صنعتی',
    'سلامتی', 'تور و سفر', 'غذا و رستوران', 'هنری', 'ورزشی'
  ];

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  void _submitAd() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('آگهی با موفقیت ثبت شد'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
      
      _formKey.currentState!.reset();
      setState(() {
        _selectedImage = null;
        _selectedCategory = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ثبت آگهی جدید')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(labelText: 'عنوان آگهی', border: OutlineInputBorder()),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'لطفاً عنوان آگهی را وارد کنید';
                  return null;
                },
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(labelText: 'دسته‌بندی', border: OutlineInputBorder()),
                items: _categories.map((String category) {
                  return DropdownMenuItem<String>(value: category, child: Text(category));
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() { _selectedCategory = newValue; });
                },
                validator: (value) {
                  if (value == null) return 'لطفاً دسته‌بندی را انتخاب کنید';
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(labelText: 'توضیحات', border: OutlineInputBorder()),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'لطفاً توضیحات را وارد کنید';
                  return null;
                },
              ),
              SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: Icon(Icons.photo_library),
                label: Text('انتخاب عکس (اختیاری)'),
              ),
              SizedBox(height: 8),
              if (_selectedImage != null) Image.file(_selectedImage!, height: 150),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitAd,
                child: Text('ثبت آگهی'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ExistingAdsScreen extends StatefulWidget {
  @override
  _ExistingAdsScreenState createState() => _ExistingAdsScreenState();
}

class _ExistingAdsScreenState extends State<ExistingAdsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedFilterCategory;

  final List<String> _categories = ['همه', 'فروشگاهی', 'خدماتی', 'املاک', 'وسایل نقلیه', 'لوازم الکترونیکی'];

  final List<Map<String, dynamic>> _ads = [
    {'title': 'فروش لباس زمستانی', 'category': 'فروشگاهی', 'description': 'لباس زمستانی اورجینال با قیمت مناسب', 'price': 250000},
    {'title': 'نیازمند منشی', 'category': 'استخدام', 'description': 'دفتر وکالت نیازمند منشی مسلط به کامپیوتر', 'price': null},
    {'title': 'آپارتمان در شمال تهران', 'category': 'املاک', 'description': 'آپارتمان ۱۰۰ متری در شمال تهران', 'price': 3500000000},
  ];

  List<Map<String, dynamic>> get _filteredAds {
    return _ads.where((ad) {
      final matchesSearch = ad['title'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          ad['description'].toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedFilterCategory == null || _selectedFilterCategory == 'همه' || ad['category'] == _selectedFilterCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('آگهی های موجود')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'جستجوی آگهی‌ها',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                suffixIcon: _searchController.text.isNotEmpty ? IconButton(
                  icon: Icon(Icons.clear), onPressed: () { setState(() { _searchController.clear(); _searchQuery = ''; }); }) : null,
              ),
              onChanged: (value) { setState(() { _searchQuery = value; }); },
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: DropdownButtonFormField<String>(
              value: _selectedFilterCategory ?? 'همه',
              decoration: InputDecoration(labelText: 'فیلتر بر اساس دسته', border: OutlineInputBorder()),
              items: _categories.map((String category) {
                return DropdownMenuItem<String>(value: category, child: Text(category));
              }).toList(),
              onChanged: (String? newValue) { setState(() { _selectedFilterCategory = newValue; }); },
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: _filteredAds.isEmpty ? Center(child: Text('هیچ آگهی یافت نشد')) : ListView.builder(
              itemCount: _filteredAds.length,
              itemBuilder: (context, index) {
                final ad = _filteredAds[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ad['title'], style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Row(children: [
                          Chip(label: Text(ad['category']), backgroundColor: Colors.blue[100]),
                          SizedBox(width: 8),
                          if (ad['price'] != null) Text('${ad['price'].toString()} تومان', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                        ]),
                        SizedBox(height: 8),
                        Text(ad['description']),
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

class ClothingStoreScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('فروشگاه لباس')),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('صفحه فروشگاه لباس', style: TextStyle(fontSize: 24)),
          SizedBox(height: 16),
          Text('این بخش در حال توسعه است...'),
        ]),
      ),
    );
  }
}
