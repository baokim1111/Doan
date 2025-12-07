import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  void _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: ListView(
        children: [
          const SizedBox(height: 10),
          const Text(
            "☎️ Liên hệ với chúng tôi",
            style: TextStyle(
              color: Colors.amber,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Bạn có thắc mắc, góp ý hay cần hỗ trợ? "
            "LATN luôn sẵn sàng lắng nghe bạn.",
            style: TextStyle(fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 20),
          _InfoTile(
            icon: Icons.email_outlined,
            title: "Email",
            value: "latn.support@gmail.com",
            onTap: () => _launch("mailto:latn.support@gmail.com"),
          ),
          _InfoTile(
            icon: Icons.phone_outlined,
            title: "Hotline",
            value: "+84 912 345 678",
            onTap: () => _launch("tel:+84912345678"),
          ),
          _InfoTile(
            icon: Icons.location_on_outlined,
            title: "Địa chỉ",
            value: "123 Nguyễn Văn Cừ, Quận 5, TP.HCM",
          ),
          const SizedBox(height: 25),
          const Text(
            "🌐 Kết nối mạng xã hội",
            style: TextStyle(
              color: Colors.amber,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 15,
            children: [
              _SocialButton(
                icon: Icons.facebook,
                color: Colors.blueAccent,
                label: "Facebook",
                url: "https://facebook.com/",
              ),
              _SocialButton(
                icon: Icons.camera_alt_outlined,
                color: Colors.purple,
                label: "Instagram",
                url: "https://instagram.com/",
              ),
              _SocialButton(
                icon: Icons.linked_camera_outlined,
                color: Colors.indigo,
                label: "LinkedIn",
                url: "https://linkedin.com/",
              ),
              _SocialButton(
                icon: Icons.web,
                color: Colors.green,
                label: "Website",
                url: "https://latn.site",
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Divider(),
          const Text(
            "LATN SHOP – Dự án tốt nghiệp 2025\n"
            "Trường Đại học Công nghệ Thông tin – UIT",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.amber, size: 26),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      subtitle: Text(value, style: const TextStyle(fontSize: 14)),
      onTap: onTap,
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String url;

  const _SocialButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.url,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: Chip(
        avatar: Icon(icon, color: Colors.white, size: 20),
        label: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 13)),
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
    );
  }
}
