import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://dcaopscgkuxcscuxcokb.supabase.co';
const supabaseKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRjYW9wc2Nna3V4Y3NjdXhjb2tiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTUwODcwMDUsImV4cCI6MjA3MDY2MzAwNX0.gLc5NI8bwbM2yz0KJE-RXIl1UimbeYHIY-frW6cr0AA';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  runApp(const FriendLMSApp());
}

class FriendLMSApp extends StatelessWidget {
  const FriendLMSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Friend LMS',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A90E2),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _error = 'Please enter email and password');
      return;
    }
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (response.session != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MainScreen(userEmail: _emailController.text),
          ),
        );
      } else {
        setState(() => _error = 'Login failed');
      }
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Login failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.school, size: 64, color: Color(0xFF4A90E2)),
              const SizedBox(height: 24),
              Text('Friend LMS', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _login,
                  child: const Text('Login'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A90E2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterPage()),
                      );
                    },
                    child: const Text(
                      'Register',
                      style: TextStyle(
                        color: Color(0xFF4A90E2),
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty || _confirmPasswordController.text.isEmpty) {
      setState(() => _error = 'Please fill all fields');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _error = 'Passwords do not match');
      return;
    }
    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (response.user != null) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful! Please login.')),
        );
      } else {
        setState(() => _error = 'Registration failed');
      }
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Registration failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_add, size: 64, color: Color(0xFF4A90E2)),
              const SizedBox(height: 24),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _register,
                  child: const Text('Register'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A90E2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final String userEmail;
  const MainScreen({super.key, required this.userEmail});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const HomeScreen(),
      const ResourcesScreen(),
      ChatScreen(userEmail: widget.userEmail),
      ProfileScreen(userEmail: widget.userEmail),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Friend LMS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Resources'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Banner
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: const Color(0xFF4A90E2),
                  child: const Icon(Icons.person, color: Colors.white, size: 36),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Welcome, John!', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Let\'s learn, share, and grow together!', style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_active, color: Color(0xFF4A90E2)),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No new notifications!')));
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Motivational Quote
            Card(
              color: const Color(0xFFB3E5FC),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text('“Learning is more fun with friends. Share, connect, and achieve together!”', style: TextStyle(fontStyle: FontStyle.italic)),
              ),
            ),
            const SizedBox(height: 24),
            // Quick Stats
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StatCard(icon: Icons.menu_book, label: 'Ebooks', value: '12'),
                _StatCard(icon: Icons.picture_as_pdf, label: 'PDFs', value: '8'),
                _StatCard(icon: Icons.video_library, label: 'Videos', value: '5'),
                _StatCard(icon: Icons.group, label: 'Friends', value: '4'),
              ],
            ),
            const SizedBox(height: 28),
            // Activity Feed
            Text('Activity Feed', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _ActivityFeed(),
            const SizedBox(height: 28),
            // Creative Quick Links
            Text('Quick Links', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _QuickLink(icon: Icons.menu_book, label: 'Ebooks'),
                _QuickLink(icon: Icons.picture_as_pdf, label: 'PDFs'),
                _QuickLink(icon: Icons.video_library, label: 'Videos'),
                _QuickLink(icon: Icons.group, label: 'Friends'),
                _QuickLink(icon: Icons.emoji_events, label: 'Achievements'),
                _QuickLink(icon: Icons.forum, label: 'Forum'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Container(
        width: 70,
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF4A90E2)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _ActivityFeed extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final activities = [
      {'user': 'John', 'action': 'shared a new ebook', 'time': '2 min ago'},
      {'user': 'Alex', 'action': 'uploaded a PDF', 'time': '10 min ago'},
      {'user': 'Jane', 'action': 'posted in forum', 'time': '30 min ago'},
      {'user': 'Mike', 'action': 'became your friend', 'time': '1 hr ago'},
    ];
    return Column(
      children: activities.map((a) => ListTile(
        leading: CircleAvatar(child: Text(a['user']![0])),
        title: Text('${a['user']} ${a['action']}'),
        subtitle: Text(a['time']!),
        dense: true,
      )).toList(),
    );
  }
}

class _QuickLink extends StatelessWidget {
  final IconData icon;
  final String label;
  const _QuickLink({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: const Color(0xFF4A90E2),
          child: Icon(icon, color: Colors.white, size: 28),
        ),
        const SizedBox(height: 8),
        Text(label),
      ],
    );
  }
}

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Resources'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.menu_book), text: 'Ebooks'),
              Tab(icon: Icon(Icons.picture_as_pdf), text: 'PDFs'),
              Tab(icon: Icon(Icons.video_library), text: 'Videos'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _EbooksTab(),
            _PDFsTab(),
            _VideosTab(),
          ],
        ),
      ),
    );
  }
}

class _EbooksTab extends StatelessWidget {
  const _EbooksTab();
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(leading: Icon(Icons.menu_book), title: Text('DSA Ebook'), subtitle: Text('Author: Alice')),
        ListTile(leading: Icon(Icons.menu_book), title: Text('Flutter for Beginners'), subtitle: Text('Author: Bob')),
      ],
    );
  }
}
class _PDFsTab extends StatelessWidget {
  const _PDFsTab();
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(leading: Icon(Icons.picture_as_pdf), title: Text('Flutter PDF'), subtitle: Text('By Jane')),
        ListTile(leading: Icon(Icons.picture_as_pdf), title: Text('Java Notes'), subtitle: Text('By Mike')),
      ],
    );
  }
}
class _VideosTab extends StatelessWidget {
  const _VideosTab();
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        ListTile(leading: Icon(Icons.video_library), title: Text('Java Video Tutorial'), subtitle: Text('Duration: 1hr')),
        ListTile(leading: Icon(Icons.video_library), title: Text('DSA Crash Course'), subtitle: Text('Duration: 2hr')),
      ],
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String userEmail;
  const ChatScreen({super.key, required this.userEmail});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final List<Map<String, String>> _friends = [
    {'name': 'John', 'email': 'john@example.com'},
    {'name': 'Alex', 'email': 'alex@example.com'},
    {'name': 'Jane', 'email': 'jane@example.com'},
    {'name': 'Mike', 'email': 'mike@example.com'},
  ];

  final List<Map<String, String>> _groups = [
    {'name': 'DSA Group', 'id': 'dsa'},
    {'name': 'Flutter Devs', 'id': 'flutter'},
    {'name': 'Exam Warriors', 'id': 'exam'},
  ];

  final Map<String, List<Map<String, String>>> _groupChats = {
    'dsa': [
      {'sender': 'John', 'text': 'Hi everyone!'},
      {'sender': 'You', 'text': 'Hello group!'},
      {'sender': 'Alex', 'text': 'Anyone has the DSA ebook?'},
    ],
    'flutter': [
      {'sender': 'Jane', 'text': 'Flutter is awesome!'},
      {'sender': 'You', 'text': 'Yes, love building UIs.'},
    ],
    'exam': [
      {'sender': 'Mike', 'text': 'Exam tips anyone?'},
      {'sender': 'You', 'text': 'Revise last year papers!'},
    ],
  };

  final Map<String, List<Map<String, String>>> _individualChats = {
    'priya@example.com': [
      {'sender': 'John', 'text': 'Hey!'},
      {'sender': 'You', 'text': 'Hi John!'},
    ],
    'alex@example.com': [
      {'sender': 'Alex', 'text': 'Hello!'},
      {'sender': 'You', 'text': 'Hi Alex!'},
    ],
    'jane@example.com': [
      {'sender': 'Jane', 'text': 'How are you?'},
      {'sender': 'You', 'text': 'I am good!'},
    ],
    'mike@example.com': [
      {'sender': 'Mike', 'text': 'Ready for the test?'},
      {'sender': 'You', 'text': 'Almost!'},
    ],
  };

  TabController? _tabController;
  String? _selectedFriendEmail;
  String? _selectedGroupId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController!.addListener(() {
      if (_tabController!.index == 0) {
        setState(() {
          _selectedFriendEmail = null;
          _selectedGroupId = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.group), text: 'Group Chat'),
            Tab(icon: Icon(Icons.person), text: 'Individual Chats'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _selectedGroupId == null
              ? _GroupList(
                  groups: _groups,
                  onTap: (id) => setState(() => _selectedGroupId = id),
                )
              : _GroupChat(
                  groupName: _groups.firstWhere((g) => g['id'] == _selectedGroupId)['name']!,
                  messages: _groupChats[_selectedGroupId!]!,
                  onSend: (msg) {
                    setState(() => _groupChats[_selectedGroupId!]!.add({'sender': 'You', 'text': msg}));
                  },
                  onBack: () => setState(() => _selectedGroupId = null),
                ),
          _selectedFriendEmail == null
              ? _FriendList(
                  friends: _friends,
                  onTap: (email) => setState(() => _selectedFriendEmail = email),
                )
              : _IndividualChat(
                  friend: _friends.firstWhere((f) => f['email'] == _selectedFriendEmail),
                  messages: _individualChats[_selectedFriendEmail!]!,
                  onSend: (msg) {
                    setState(() => _individualChats[_selectedFriendEmail!]!.add({'sender': 'You', 'text': msg}));
                  },
                  onBack: () => setState(() => _selectedFriendEmail = null),
                ),
        ],
      ),
    );
  }
}

class _GroupList extends StatelessWidget {
  final List<Map<String, String>> groups;
  final void Function(String groupId) onTap;
  const _GroupList({required this.groups, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: groups.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final group = groups[index];
        return ListTile(
          leading: CircleAvatar(child: Text(group['name']![0])),
          title: Text(group['name']!),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () => onTap(group['id']!),
        );
      },
    );
  }
}

class _GroupChat extends StatefulWidget {
  final String groupName;
  final List<Map<String, String>> messages;
  final void Function(String) onSend;
  final VoidCallback onBack;
  const _GroupChat({required this.groupName, required this.messages, required this.onSend, required this.onBack});

  @override
  State<_GroupChat> createState() => _GroupChatState();
}

class _GroupChatState extends State<_GroupChat> {
  final TextEditingController _controller = TextEditingController();

  void _send() {
    if (_controller.text.trim().isEmpty) return;
    widget.onSend(_controller.text.trim());
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppBar(
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onBack),
          title: Text(widget.groupName),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: widget.messages.length,
            itemBuilder: (context, index) {
              final msg = widget.messages[index];
              final isMe = msg['sender'] == 'You';
              return Align(
                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isMe ? const Color(0xFF4A90E2) : Colors.grey[300],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(msg['sender']!, style: TextStyle(fontWeight: FontWeight.bold, color: isMe ? Colors.white : Colors.black)),
                      const SizedBox(height: 2),
                      Text(msg['text']!, style: TextStyle(color: isMe ? Colors.white : Colors.black)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(hintText: 'Type a message...'),
                  onSubmitted: (_) => _send(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: Color(0xFF4A90E2)),
                onPressed: _send,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FriendList extends StatelessWidget {
  final List<Map<String, String>> friends;
  final void Function(String email) onTap;
  const _FriendList({required this.friends, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: friends.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final friend = friends[index];
        return ListTile(
          leading: CircleAvatar(child: Text(friend['name']![0])),
          title: Text(friend['name']!),
          subtitle: Text(friend['email']!),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () => onTap(friend['email']!),
        );
      },
    );
  }
}

class _IndividualChat extends StatefulWidget {
  final Map<String, String> friend;
  final List<Map<String, String>> messages;
  final void Function(String) onSend;
  final VoidCallback onBack;
  const _IndividualChat({required this.friend, required this.messages, required this.onSend, required this.onBack});

  @override
  State<_IndividualChat> createState() => _IndividualChatState();
}

class _IndividualChatState extends State<_IndividualChat> {
  final TextEditingController _controller = TextEditingController();

  void _send() {
    if (_controller.text.trim().isEmpty) return;
    widget.onSend(_controller.text.trim());
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppBar(
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onBack),
          title: Text(widget.friend['name']!),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: widget.messages.length,
            itemBuilder: (context, index) {
              final msg = widget.messages[index];
              final isMe = msg['sender'] == 'You';
              return Align(
                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isMe ? const Color(0xFF4A90E2) : Colors.grey[300],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(msg['sender']!, style: TextStyle(fontWeight: FontWeight.bold, color: isMe ? Colors.white : Colors.black)),
                      const SizedBox(height: 2),
                      Text(msg['text']!, style: TextStyle(color: isMe ? Colors.white : Colors.black)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(hintText: 'Type a message...'),
                  onSubmitted: (_) => _send(),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send, color: Color(0xFF4A90E2)),
                onPressed: _send,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProfileScreen extends StatefulWidget {
  final String userEmail;
  const ProfileScreen({super.key, required this.userEmail});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _name;
  String _college = '';
  String _bio = '';
  String _interests = '';
  String _phoneNumber = '';
  bool _editing = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _collegeController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _interestsController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Use email username as initial name
    _name = widget.userEmail.split('@')[0];
    _nameController.text = _name;
    _collegeController.text = _college;
    _bioController.text = _bio;
    _interestsController.text = _interests;
    _phoneNumberController.text = _phoneNumber;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _collegeController.dispose();
    _bioController.dispose();
    _interestsController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    setState(() {
      _name = _nameController.text.trim().isEmpty ? _name : _nameController.text.trim();
      _college = _collegeController.text.trim();
      _bio = _bioController.text.trim();
      _interests = _interestsController.text.trim();
      _phoneNumber = _phoneNumberController.text.trim();
      _editing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully!')),
    );
  }

  void _editProfile() {
    setState(() {
      _editing = true;
      _nameController.text = _name;
      _collegeController.text = _college;
      _bioController.text = _bio;
      _interestsController.text = _interests;
      _phoneNumberController.text = _phoneNumber;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(context).primaryColor,
                    child: Text(
                      _name.isNotEmpty ? _name[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 36, color: Colors.white),
                    ),
                  ),
                  if (_editing)
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, color: Colors.white),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Photo upload feature coming soon!')),
                          );
                        },
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(widget.userEmail, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 32),
              if (_editing) ...[
                _buildTextField(_nameController, 'Display Name', Icons.person),
                _buildTextField(_collegeController, 'College/University', Icons.school),
                _buildTextField(_phoneNumberController, 'Phone Number', Icons.phone),
                _buildTextField(_bioController, 'Bio', Icons.description, maxLines: 3),
                _buildTextField(_interestsController, 'Interests (comma separated)', Icons.interests),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() => _editing = false);
                      },
                      icon: const Icon(Icons.cancel),
                      label: const Text('Cancel'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _saveProfile,
                      icon: const Icon(Icons.save),
                      label: const Text('Save'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                _buildInfoCard('Display Name', _name, Icons.person),
                if (_college.isNotEmpty) _buildInfoCard('College/University', _college, Icons.school),
                if (_phoneNumber.isNotEmpty) _buildInfoCard('Phone Number', _phoneNumber, Icons.phone),
                if (_bio.isNotEmpty) _buildInfoCard('Bio', _bio, Icons.description),
                if (_interests.isNotEmpty) _buildInfoCard('Interests', _interests, Icons.interests),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _editProfile,
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Profile'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        subtitle: Text(value, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}