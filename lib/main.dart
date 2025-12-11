import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: true,
      tools: const [...DevicePreview.defaultTools],
      builder: (context) => MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _themeMode,
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      home: NotesApp(
        onThemeChanged: (mode) {
          setState(() {
            _themeMode = mode;
          });
        },
      ),
    );
  }
}

class NotesApp extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;

  NotesApp({required this.onThemeChanged});

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  int _selectedTab = 0;
  int _selectedBottomNav = 0;
  ThemeMode _themeMode = ThemeMode.light;
  final List<Map<String, dynamic>> _allNotes = [];
  final List<Map<String, dynamic>> _importantNotes = [];
  final List<Map<String, dynamic>> _reminders = [];

  // Profil ma'lumotlari
  Map<String, dynamic> _profile = {
    "name": "John Doe",
    "email": "john.doe@example.com",
    "phone": "+1234567890",
    "avatar": "https://i.pravatar.cc/150?img=1",
    "notesCount": 0,
    "joinedDate": "2024-01-15",
  };

  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Namuna ma'lumotlar
    _allNotes.addAll([
      {"title": "Lorem one two three", "desc": "", "isImportant": false, "hasReminder": false, "time": DateTime.now().subtract(Duration(hours: 2))},
      {"title": "Title", "desc": "Description", "isImportant": true, "hasReminder": false, "time": DateTime.now().subtract(Duration(days: 1))},
      {"title": "Meeting with team", "desc": "Discuss new project", "isImportant": true, "hasReminder": true, "time": DateTime.now()},
      {"title": "Shopping list", "desc": "Milk, Eggs, Bread", "isImportant": false, "hasReminder": false, "time": DateTime.now()},
    ]);

    _reminders.addAll([
      {"title": "Go to office", "time": "10:15 pm", "repeat": "Daily", "isDone": false, "dateTime": DateTime.now().add(Duration(hours: 2))},
      {"title": "Call mom", "time": "11:30 am", "repeat": "Weekly", "isDone": false, "dateTime": DateTime.now().add(Duration(days: 1))},
      {"title": "Gym workout", "time": "7:00 pm", "repeat": "Daily", "isDone": true, "dateTime": DateTime.now().subtract(Duration(hours: 3))},
      {"title": "Dentist appointment", "time": "3:45 pm", "repeat": "Once", "isDone": true, "dateTime": DateTime.now().subtract(Duration(days: 1))},
    ]);

    // Profilni yangilash
    _profile["notesCount"] = _allNotes.length;

    // Important notes filtrlash
    _updateImportantNotes();
  }

  void _updateImportantNotes() {
    _importantNotes.clear();
    _importantNotes.addAll(_allNotes.where((note) => note["isImportant"] == true).toList());
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 5) {
      return "Tun";
    } else if (hour < 12) {
      return "Xayrli tong";
    } else if (hour < 18) {
      return "Xayrli kun";
    } else {
      return "Kechqurun";
    }
  }

  String _formatNoteTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inSeconds < 60) {
      return "Hozirgina";
    } else if (difference.inMinutes < 60) {
      return "${difference.inMinutes} daqiqa oldin";
    } else if (difference.inHours < 24) {
      return "${difference.inHours} soat oldin";
    } else if (difference.inDays == 1) {
      return "Kecha";
    } else if (difference.inDays < 7) {
      return "${difference.inDays} kun oldin";
    } else {
      return DateFormat('dd/MM/yyyy').format(time);
    }
  }

  void _toggleNoteImportance(int index) {
    setState(() {
      _allNotes[index]["isImportant"] = !_allNotes[index]["isImportant"];
      _updateImportantNotes();
    });
  }

  void _toggleReminderStatus(int index) {
    setState(() {
      _reminders[index]["isDone"] = !_reminders[index]["isDone"];
    });
  }

  void _deleteNote(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("O'chirish"),
        content: Text("Ushbu eslatmani o'chirishni xohlaysizmi?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Bekor qilish"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _allNotes.removeAt(index);
                _profile["notesCount"] = _allNotes.length;
                _updateImportantNotes();
              });
              Navigator.pop(context);
            },
            child: Text("O'chirish", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );
  }

  void _addNote() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Yangi eslatma"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: "Sarlavha",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: _descCtrl,
                decoration: InputDecoration(
                  labelText: "Tavsif",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Bekor qilish"),
            ),
            ElevatedButton(
              onPressed: () {
                if (_titleCtrl.text.isNotEmpty) {
                  setState(() {
                    _allNotes.add({
                      "title": _titleCtrl.text,
                      "desc": _descCtrl.text,
                      "isImportant": false,
                      "hasReminder": false,
                      "time": DateTime.now(),
                    });
                    _profile["notesCount"] = _allNotes.length;
                    _updateImportantNotes();
                  });
                  _titleCtrl.clear();
                  _descCtrl.clear();
                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Eslatma qo'shildi!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              child: Text("Saqlash"),
            ),
          ],
        );
      },
    );
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
      widget.onThemeChanged(_themeMode);
    });
  }

  Widget _buildNotesList(List<Map<String, dynamic>> notes) {
    return ListView.builder(
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 2,
          child: ListTile(
            title: Text(
              note["title"],
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (note["desc"].isNotEmpty)
                  Text(note["desc"], style: TextStyle(fontSize: 14)),
                SizedBox(height: 4),
                Text(
                  _formatNoteTime(note["time"]),
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    note["isImportant"] ? Icons.star : Icons.star_border,
                    color: note["isImportant"] ? Colors.amber : Colors.grey,
                  ),
                  onPressed: () => _toggleNoteImportance(
                      _allNotes.indexWhere((n) => n["title"] == note["title"])
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.grey),
                  onPressed: () => _deleteNote(
                      _allNotes.indexWhere((n) => n["title"] == note["title"])
                  ),
                ),
              ],
            ),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(note["title"]),
                  content: Text(note["desc"].isNotEmpty ? note["desc"] : "Tavsif yo'q"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text("Yopish"),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildRemindersSection(String title, List<Map<String, dynamic>> reminders, bool isDone) {
    final filtered = reminders.where((r) => r["isDone"] == isDone).toList();

    if (filtered.isEmpty) {
      return SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text("Barchasi"),
              ),
            ],
          ),
          ...filtered.map((reminder) => Card(
            margin: EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isDone ? Colors.green : Colors.blue,
                child: Icon(
                  isDone ? Icons.check : Icons.access_time,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              title: Text(reminder["title"]),
              subtitle: Text("${reminder["time"]} · ${reminder["repeat"]}"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      reminder["isDone"] ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: reminder["isDone"] ? Colors.green : Colors.grey,
                    ),
                    onPressed: () => _toggleReminderStatus(reminders.indexOf(reminder)),
                  ),
                  IconButton(
                    icon: Icon(Icons.more_vert),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildProfilePage() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 20),

          // Profil rasmi
          CircleAvatar(
            radius: 60,
            backgroundImage: NetworkImage(_profile["avatar"]),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.bottomRight,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.blue,
                    child: IconButton(
                      icon: Icon(Icons.camera_alt, size: 18, color: Colors.white),
                      onPressed: () {},
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // Ism
          Text(
            _profile["name"],
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 5),

          // Email
          Text(
            _profile["email"],
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),

          SizedBox(height: 30),

          // Statistikalar
          Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Statistika", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Icon(Icons.bar_chart, color: Colors.blue),
                    ],
                  ),
                  SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text(
                            _profile["notesCount"].toString(),
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                          ),
                          Text("Eslatmalar", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            _importantNotes.length.toString(),
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.amber),
                          ),
                          Text("Muhim", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            _reminders.length.toString(),
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                          ),
                          Text("Eslatmalar", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 20),

          // Sozlamalar
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.person, color: Colors.blue),
                  title: Text("Profil ma'lumotlari"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.notifications, color: Colors.green),
                  title: Text("Bildirishnomalar"),
                  trailing: Switch(value: true, onChanged: (v) {}),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.dark_mode, color: Colors.purple),
                  title: Text(_themeMode == ThemeMode.dark ? "Yorug' rejim" : "Qorong'i rejim"),
                  trailing: Switch(
                    value: _themeMode == ThemeMode.dark,
                    onChanged: (value) {
                      _toggleTheme();
                    },
                  ),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.language, color: Colors.orange),
                  title: Text("Til"),
                  subtitle: Text("O'zbekcha"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.security, color: Colors.red),
                  title: Text("Xavfsizlik"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.help, color: Colors.blueGrey),
                  title: Text("Yordam va qo'llanma"),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              ],
            ),
          ),

          SizedBox(height: 20),

          // Chiqish tugmasi
          ElevatedButton.icon(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text("Chiqish"),
                  content: Text("Hisobingizdan chiqishni xohlaysizmi?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text("Bekor qilish"),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text("Chiqish"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    ),
                  ],
                ),
              );
            },
            icon: Icon(Icons.exit_to_app),
            label: Text("Chiqish"),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 50),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),

          SizedBox(height: 30),

          // Versiya
          Text(
            "Versiya 1.0.0",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: _selectedBottomNav == 3
            ? AppBar(
          title: Text("Profil"),
          actions: [
            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () {},
            ),
          ],
        )
            : AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getGreeting(),
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              Text(
                "Eslatmalarim",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(_themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
              onPressed: _toggleTheme,
              tooltip: _themeMode == ThemeMode.dark ? "Yorug' rejim" : "Qorong'i rejim",
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: "Barchasi", icon: Icon(Icons.list)),
              Tab(text: "Eslatmalar", icon: Icon(Icons.notifications)),
              Tab(text: "Muhim", icon: Icon(Icons.star)),
            ],
            onTap: (index) {
              setState(() {
                _selectedTab = index;
              });
            },
          ),
        ),

        body: _selectedBottomNav == 3
            ? _buildProfilePage()
            : TabBarView(
          children: [
            // BARCHASI tab
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      "Barcha eslatmalar (${_allNotes.length})",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildNotesList(_allNotes),
                ],
              ),
            ),

            // ESLATMALAR tab
            SingleChildScrollView(
              child: Column(
                children: [
                  _buildRemindersSection("Kutilayotgan", _reminders, false),
                  if (_reminders.any((r) => r["isDone"] == true))
                    Divider(),
                  _buildRemindersSection("Bajarilgan", _reminders, true),
                ],
              ),
            ),

            // MUHIM tab
            _importantNotes.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "Muhim eslatmalar yo'q",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  Text(
                    "Eslatmalarni yulduzcha bilan belgilang",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
                : SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      "Muhim eslatmalar (${_importantNotes.length})",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildNotesList(_importantNotes),
                ],
              ),
            ),
          ],
        ),

        floatingActionButton: _selectedBottomNav == 3
            ? null
            : FloatingActionButton(
          onPressed: _addNote,
          backgroundColor: Colors.blue,
          child: Icon(Icons.add, color: Colors.white),
          tooltip: 'Yangi eslatma',
        ),

        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedBottomNav,
          onTap: (index) {
            setState(() {
              _selectedBottomNav = index;
            });
            if (index == 0 && _selectedTab != 0) {
              setState(() {
                _selectedTab = 0;
              });
            } else if (index == 1) {
              setState(() {
                _selectedTab = 1;
              });
            } else if (index == 2) {
              setState(() {
                _selectedTab = 2;
              });
            }
          },
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Bosh sahifa',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications),
              label: 'Eslatmalar',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.star),
              label: 'Muhim',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}