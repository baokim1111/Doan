import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: ListView(
        children: [
          const SizedBox(height: 10),
          const Text(
            "💬 Về chúng tôi",
            style: TextStyle(
              color: Colors.amber,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "LATN Shop là dự án thương mại điện tử toàn diện được phát triển "
            "bởi nhóm sinh viên trong khuôn khổ đồ án tốt nghiệp. "
            "Mục tiêu của chúng tôi là tạo ra một nền tảng mua sắm thời trang "
            "hiện đại, dễ sử dụng và đồng bộ trên cả Web và Mobile.",
            style: TextStyle(fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 20),
          const Text(
            "🌟 Sứ mệnh",
            style: TextStyle(
              color: Colors.amber,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            "Mang lại trải nghiệm mua sắm tiện lợi, an toàn và cá nhân hoá nhất cho người dùng.",
            style: TextStyle(fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 20),
          const Text(
            "👨‍💻 Đội ngũ phát triển",
            style: TextStyle(
              color: Colors.amber,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          _MemberCard(
            name: "Trần Hữu Ái Anh",
            role: "Trưởng nhóm - Fullstack Developer",
          ),
          _MemberCard(
            name: "Kim Quốc Bảo",
            role: "Backend Developer (NestJS + Prisma)",
          ),
          _MemberCard(
            name: "Trần Gia Bảo",
            role: "Frontend Developer (React + Flutter)",
          ),

          const SizedBox(height: 30),
          const Text(
            "📅 Phiên bản: 1.0.0",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 10),
          const Text(
            "© 2025 LATN Project – Tất cả các quyền được bảo lưu.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final String name;
  final String role;
  const _MemberCard({required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Colors.black,
          child: Icon(Icons.person, color: Colors.amber),
        ),
        title: Text(name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text(role),
      ),
    );
  }
}
