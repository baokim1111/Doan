import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../api/api_config.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool loading = true;
  bool saving = false;
  bool editingProfile = false;

  String name = "";
  String email = "";
  String token = "";
  String userId = "";

  List<dynamic> addresses = [];
  List<dynamic> provinces = [];

  @override
  void initState() {
    super.initState();
    _initData();
  }

  // ================= INIT =================
  Future<void> _initData() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token') ?? '';
    final userStr = prefs.getString('user');
    if (userStr != null) {
      final user = jsonDecode(userStr);
      userId = user['id'] ?? '';
    }
    await Future.wait([
      _fetchProfile(),
      _fetchAddresses(),
      _loadProvinces(),
    ]);
  }

  // ================= PROFILE =================
  Future<void> _fetchProfile() async {
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/users/me'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          name = data['name'] ?? '';
          email = data['email'] ?? '';
        });
      }
    } catch (e) {
      debugPrint('❌ Lỗi tải hồ sơ: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _updateProfile() async {
    setState(() => saving = true);
    try {
      final res = await http.patch(
        Uri.parse('${ApiConfig.baseUrl}/users/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'name': name.trim()}),
      );
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Cập nhật hồ sơ thành công!')),
        );
        setState(() => editingProfile = false);
      }
    } catch (e) {
      debugPrint('❌ Lỗi lưu hồ sơ: $e');
    } finally {
      setState(() => saving = false);
    }
  }

  // ================= ADDRESS =================
  Future<void> _fetchAddresses() async {
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/address'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        setState(() => addresses = jsonDecode(res.body));
      }
    } catch (e) {
      debugPrint('❌ Lỗi tải danh sách địa chỉ: $e');
    }
  }

  Future<void> _deleteAddress(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Xác nhận xoá"),
        content: const Text("Bạn có chắc muốn xoá địa chỉ này?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Huỷ")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Xoá")),
        ],
      ),
    );
    if (ok != true) return;

    try {
      final res = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/address/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200 || res.statusCode == 204) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("🗑️ Đã xoá địa chỉ!")),
        );
        _fetchAddresses();
      }
    } catch (e) {
      debugPrint('❌ Lỗi xoá địa chỉ: $e');
    }
  }

  // ================= LOCATION API =================
  Future<void> _loadProvinces() async {
    try {
      final res = await http.get(Uri.parse('http://esgoo.net/api-tinhthanh/1/0.htm'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() => provinces = data['data']);
      }
    } catch (e) {
      debugPrint('❌ Lỗi tải danh sách tỉnh: $e');
    }
  }

  Future<List<dynamic>> _loadDistricts(String provinceId) async {
    final res = await http.get(Uri.parse('http://esgoo.net/api-tinhthanh/2/$provinceId.htm'));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['data'];
    }
    return [];
  }

  Future<List<dynamic>> _loadWards(String districtId) async {
    final res = await http.get(Uri.parse('http://esgoo.net/api-tinhthanh/3/$districtId.htm'));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['data'];
    }
    return [];
  }

  // ================= FORM =================
  Future<void> _openAddressDialog([Map<String, dynamic>? addr]) async {
    final editing = Map<String, dynamic>.from(addr ?? {
      "recipient": name,
      "phone": "",
      "province": "",
      "district": "",
      "ward": "",
      "street": "",
      "isDefault": false,
    });

    List<dynamic> localDistricts = [];
    List<dynamic> localWards = [];

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: Text(editing['id'] != null ? "✏️ Sửa địa chỉ" : "➕ Thêm địa chỉ"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: "Người nhận"),
                  controller: TextEditingController(text: editing['recipient']),
                  onChanged: (v) => editing['recipient'] = v,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: "Số điện thoại"),
                  controller: TextEditingController(text: editing['phone']),
                  onChanged: (v) => editing['phone'] = v,
                ),
                // Province
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: "Tỉnh / Thành phố"),
                  value: provinces.any((p) => p['name'] == editing['province'])
                      ? editing['province']
                      : null,
                  items: provinces.map<DropdownMenuItem<String>>((p) {
                    final name = (p['name'] ?? '').toString();
                    return DropdownMenuItem<String>(value: name, child: Text(name));
                  }).toList(),
                  onChanged: (v) async {
                    editing['province'] = v ?? '';
                    editing['district'] = '';
                    editing['ward'] = '';
                    final selected =
                        provinces.firstWhere((p) => p['name'] == v, orElse: () => {});
                    if (selected.isNotEmpty) {
                      final data = await _loadDistricts(selected['id']);
                      setDialog(() => localDistricts = data);
                    }
                  },
                ),
                // District
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: "Quận / Huyện"),
                  value: localDistricts.any((d) => d['name'] == editing['district'])
                      ? editing['district']
                      : null,
                  items: localDistricts.map<DropdownMenuItem<String>>((d) {
                    final name = (d['name'] ?? '').toString();
                    return DropdownMenuItem<String>(value: name, child: Text(name));
                  }).toList(),
                  onChanged: (v) async {
                    editing['district'] = v ?? '';
                    final selected =
                        localDistricts.firstWhere((d) => d['name'] == v, orElse: () => {});
                    if (selected.isNotEmpty) {
                      final data = await _loadWards(selected['id']);
                      setDialog(() => localWards = data);
                    }
                  },
                ),
                // Ward
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: "Phường / Xã"),
                  value: localWards.any((w) => w['name'] == editing['ward'])
                      ? editing['ward']
                      : null,
                  items: localWards.map<DropdownMenuItem<String>>((w) {
                    final name = (w['name'] ?? '').toString();
                    return DropdownMenuItem<String>(value: name, child: Text(name));
                  }).toList(),
                  onChanged: (v) => setDialog(() => editing['ward'] = v ?? ''),
                ),
                TextField(
                  decoration: const InputDecoration(labelText: "Đường / Số nhà"),
                  controller: TextEditingController(text: editing['street']),
                  onChanged: (v) => editing['street'] = v,
                ),
                SwitchListTile(
                  title: const Text("Đặt làm mặc định"),
                  value: editing['isDefault'] ?? false,
                  onChanged: (v) => setDialog(() => editing['isDefault'] = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Huỷ")),
            ElevatedButton(
              onPressed: () async {
                final payload = {
                  "userId": userId,
                  "recipient": editing["recipient"],
                  "phone": editing["phone"],
                  "province": editing["province"],
                  "district": editing["district"],
                  "ward": editing["ward"],
                  "street": editing["street"],
                  "isDefault": editing["isDefault"] ?? false,
                };

                if (editing['id'] != null) {
                  await http.patch(
                    Uri.parse('${ApiConfig.baseUrl}/address/${editing["id"]}'),
                    headers: {
                      'Authorization': 'Bearer $token',
                      'Content-Type': 'application/json',
                    },
                    body: jsonEncode(payload),
                  );
                } else {
                  await http.post(
                    Uri.parse('${ApiConfig.baseUrl}/address'),
                    headers: {
                      'Authorization': 'Bearer $token',
                      'Content-Type': 'application/json',
                    },
                    body: jsonEncode(payload),
                  );
                }

                Navigator.pop(context);
                _fetchAddresses();
              },
              child: const Text("Lưu"),
            ),
          ],
        ),
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("👤 Hồ sơ cá nhân"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await _fetchProfile();
                await _fetchAddresses();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Hồ sơ cá nhân", style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 10),
                    TextField(
                      decoration: const InputDecoration(labelText: "Email"),
                      readOnly: true,
                      controller: TextEditingController(text: email),
                    ),
                    TextField(
                      decoration: const InputDecoration(labelText: "Tên hiển thị"),
                      controller: TextEditingController(text: name),
                      readOnly: !editingProfile,
                      onChanged: (v) => name = v,
                    ),
                    const SizedBox(height: 8),
                    if (!editingProfile)
                      OutlinedButton(
                        onPressed: () => setState(() => editingProfile = true),
                        child: const Text("Sửa hồ sơ"),
                      )
                    else
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: saving ? null : _updateProfile,
                            child: saving
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text("Lưu thay đổi"),
                          ),
                          const SizedBox(width: 10),
                          TextButton(
                            onPressed: () => setState(() => editingProfile = false),
                            child: const Text("Huỷ"),
                          )
                        ],
                      ),
                    const Divider(height: 30),
                                    // 🟡 Thêm 3 nút chức năng mới
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Text("🎟️"),
                          label: const Text("Ví Voucher"),
                          onPressed: () => Navigator.pushNamed(
                              context, '/voucher-wallet'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.receipt_long),
                          label: const Text("Đơn hàng của bạn"),
                          onPressed: () =>
                              Navigator.pushNamed(context, '/my-orders'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Text("🎡"),
                          label: const Text("Trò chơi may mắn"),
                          onPressed: () =>
                              Navigator.pushNamed(context, '/lucky-wheel'),
                        ),
                      ),
                    ],
                  ),
                    const Divider(height: 30),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Địa chỉ liên hệ", style: Theme.of(context).textTheme.titleMedium),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.add),
                          label: const Text("Thêm địa chỉ"),
                          onPressed: () => _openAddressDialog(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...addresses.map((a) {
                      final bool isDefault = a['isDefault'] == true;
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                              color: isDefault ? Colors.green : Colors.transparent, width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const Icon(Icons.home_outlined),
                          title: Text("${a['recipient']} — ${a['phone']}"),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${a['street']}, ${a['ward']}, ${a['district']}, ${a['province']}"),
                              if (isDefault)
                                const Text("(Mặc định)",
                                    style: TextStyle(
                                        color: Colors.green, fontWeight: FontWeight.w600)),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _openAddressDialog(a),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteAddress(a['id']),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
    );
  }
}
