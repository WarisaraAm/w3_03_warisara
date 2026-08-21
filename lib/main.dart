import 'package:flutter/material.dart';
import 'package:w3_03_warisara/api_service.dart';
import 'package:w3_03_warisara/model.dart';

void main() {
  runApp(const MyApp());
}

// ==========================================
// 1. ส่วนกำหนดธีมและตั้งค่าแอปพลิเคชัน (MyApp)
// ==========================================
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // ซ่อนแถบ Debug มุมขวาบน
      title: 'Student Directory',

      // การตั้งค่าธีมหลักของแอป
      theme: ThemeData(
        useMaterial3: true,
        // กำหนด Seed Color และโทนสีเขียวมรกต
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F5132), // สีเขียวมรกตเข้ม
          primary: const Color(0xFF0F5132),
          secondary: const Color(0xFF198754), // สีเขียวสว่าง
          surface: const Color(0xFFF4F9F5),   // สีพื้นหลังส่วนประกอบ
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F9F5), // สีพื้นหลังของทุกหน้า (เขียวอ่อนนวล)

        // กำหนดสไตล์ให้กับ แถบ AppBar ด้านบน
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F5132),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 2,
        ),
      ),
      home: const MyHomePage(title: 'รายชื่อนักเรียน'),
    );
  }
}

// ==========================================
// 2. หน้าหลักสำหรับแสดงรายการนักเรียน (MyHomePage)
// ==========================================
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.title,
            style: const TextStyle(fontWeight: FontWeight.bold)
        ),
      ),

      // ดึงข้อมูลจาก API แบบ Asynchronous
      body: FutureBuilder<List<Model>>(
        future: ApiService.fetchStudent(), // เรียกฟังก์ชันดึงข้อมูลนักเรียน
        builder: (context, snapshot) {

          // สถานะที่ 1: กำลังโหลดข้อมูล -> แสดงไอคอนหมุนโหลดสีเขียว
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF0F5132)),
            );
          }

          // สถานะที่ 2: เกิดข้อผิดพลาด -> แสดงข้อความแจ้งเตือน
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "เกิดข้อผิดพลาด: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          // สถานะที่ 3: ไม่มีข้อมูล
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("ไม่พบข้อมูลนักเรียน"));
          }

          // สถานะที่ 4: โหลดข้อมูลสำเร็จ -> นำข้อมูลมาเก็บในตัวแปร students
          final students = snapshot.data!;

          // สร้างรายการ Scrollable ด้วย ListView.builder
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final s = students[index]; // ดึงข้อมูลนักเรียนทีละคนตาม index

              // การ์ดแสดงข้อมูลนักเรียนแต่ละคน
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16), // ปรับมุมโค้งมน
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      // --- ฝั่งซ้าย: รูปโปรไฟล์รูปวงกลมพร้อมกรอบสีเขียว ---
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF198754), width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.green.shade100,
                          backgroundImage: NetworkImage(s.avatar), // ดึงรูปภาพจาก URL
                        ),
                      ),
                      const SizedBox(width: 16),

                      // --- ตรงกลาง: ข้อมูลชื่อ และ เบอร์โทรศัพท์ ---
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF14452F),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.phone, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(
                                  s.phone,
                                  style: TextStyle(color: Colors.grey.shade700),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // --- ฝั่งขวา: ปุ่มกดดูรายละเอียด ---
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF198754),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        // เมื่อกดปุ่ม นำทางไปยังหน้า DetailPage พร้อมส่งวัตถุ s (student) ไปด้วย
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => DetailPage(student: s)),
                        ),
                        child: const Text("รายละเอียด"),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ==========================================
// 3. หน้าแสดงรายละเอียดข้อมูลส่วนตัว (DetailPage)
// ==========================================
class DetailPage extends StatelessWidget {
  final Model student; // รับข้อมูลนักเรียนที่ส่งมาจากหน้าหลัก

  const DetailPage({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(student.name), // แสดงชื่อนักเรียนบน AppBar
      ),
      // ใช้ SingleChildScrollView เพื่อรองรับการเลื่อนหน้าจอเมื่อข้อความยาวเกิน
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 20),

              // --- รูปโปรไฟล์ขนาดใหญ่พร้อมเงาตกกระทบ ---
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: 70,
                  backgroundColor: Colors.green.shade100,
                  backgroundImage: NetworkImage(student.avatar),
                ),
              ),
              const SizedBox(height: 20),

              // --- แสดงชื่อขนาดใหญ่ ---
              Text(
                student.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F5132),
                ),
              ),
              const SizedBox(height: 20),

              // --- การ์ดรวบรวมรายการข้อมูลรายละเอียด ---
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // เรียกใช้งานฟังก์ชันสร้างแถวข้อมูล _buildDetailRow
                      _buildDetailRow(Icons.badge_outlined, "ID", student.id),
                      const Divider(),
                      _buildDetailRow(Icons.cake_outlined, "วันเกิด", student.birthdate),
                      const Divider(),
                      _buildDetailRow(Icons.phone_outlined, "เบอร์โทร", student.phone),
                      const Divider(),
                      _buildDetailRow(Icons.home_outlined, "ที่อยู่", student.address),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // 4. Helper Widget สำหรับสร้างแถวแสดงข้อมูลแต่ละไอเทม
  // ==========================================
  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // จัดตำแหน่งให้อยู่ด้านบนสุดกรณีข้อความยาวหลายบรรทัด
        children: [
          Icon(icon, color: const Color(0xFF198754)), // ไอคอนนำหน้า
          const SizedBox(width: 12),

          // หัวข้อรายการ (กำหนดความกว้างคงที่เพื่อให้ข้อความตรงกันทุกแถว)
          SizedBox(
            width: 70,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),

          // ข้อมูลจริง (ใช้ Expanded เพื่อให้ตัดขึ้นบรรทัดใหม่อัตโนมัติเมื่อข้อความยาวเกิน)
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}