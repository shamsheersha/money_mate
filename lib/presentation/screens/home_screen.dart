import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moneymate_mt/data/datasources/local_storage.dart';
import 'package:moneymate_mt/logic/blocs/auth/auth_bloc.dart';
import 'package:moneymate_mt/logic/blocs/auth/auth_event.dart';
import 'package:moneymate_mt/presentation/screens/login_screen.dart';

import 'package:moneymate_mt/presentation/screens/transaction_screens/dashboard_screen.dart';
import 'package:moneymate_mt/presentation/screens/transaction_screens/transaction_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const TransactionHistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder(
          future: LocalStorage.getCurrentUserData(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Text('...', style: TextStyle(color: Colors.white));
            } else if (snapshot.hasData &&
                snapshot.data != null &&
                snapshot.data!['name'] != null) {
              return Text(
                'Hello, ${snapshot.data!['name']}',
                style: const TextStyle(color: Colors.white),
              );
            } else {
              return const Text('Hello', style: TextStyle(color: Colors.white));
            }
          },
        ),
        backgroundColor: const Color(0xFF2E7D32),
        actions: [
          IconButton(
            onPressed: () async {
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text(
                        'Logout',
                        style: TextStyle(color: Color(0xFF2E7D32)),
                      ),
                    ),
                  ],
                ),
              );
              if (shouldLogout == true) {
                context.read<AuthBloc>().add(LogoutRequested());
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            tooltip: 'Log Out',
            icon: Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard,color: Colors.white,),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history,color: Colors.white,), label: 'History',),
        ],
        backgroundColor: Color(0xFF2E7D32),
      ),
    );
  }
}
