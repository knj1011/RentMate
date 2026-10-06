import 'package:flutter/material.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {

  final TextEditingController searchController =
      TextEditingController();

  final List<Map<String, dynamic>> users = [
    {
      "name": "Kinjal Solanki",
      "email": "kinjal@gmail.com",
      "role": "Tenant",
      "status": "Active",
    },
    {
      "name": "Rahul Patel",
      "email": "rahul@gmail.com",
      "role": "Property Owner",
      "status": "Active",
    },
    {
      "name": "Neha Shah",
      "email": "neha@gmail.com",
      "role": "Tenant",
      "status": "Blocked",
    },
    {
      "name": "Amit Joshi",
      "email": "amit@gmail.com",
      "role": "Property Owner",
      "status": "Active",
    },
  ];

  String searchText = "";

  @override
  Widget build(BuildContext context) {

    final filteredUsers = users.where((user) {
      return user["name"]
          .toString()
          .toLowerCase()
          .contains(searchText.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),

      appBar: AppBar(
        title: const Text("Manage Users"),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
              decoration: InputDecoration(
                hintText: "Search users...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredUsers.length,
              itemBuilder: (context, index) {

                final user = filteredUsers[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(

                    leading: CircleAvatar(
                      backgroundColor:
                          const Color(0xFFE8F5E9),
                      child: Text(
                        user["name"][0],
                        style: const TextStyle(
                          color: Color(0xFF2E7D32),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    title: Text(
                      user["name"],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Text(
                      "${user["email"]}\n${user["role"]}",
                    ),

                    isThreeLine: true,

                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {

                        if (value == "delete") {
                          _deleteUser(index);
                        }

                        if (value == "status") {
                          _changeStatus(index);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: "status",
                          child: Text("Change Status"),
                        ),
                        PopupMenuItem(
                          value: "delete",
                          child: Text("Delete"),
                        ),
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

  void _deleteUser(int index) {

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete User"),
          content: const Text(
            "Are you sure you want to delete this user?",
          ),
          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () {
                setState(() {
                  users.removeAt(index);
                });

                Navigator.pop(context);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  void _changeStatus(int index) {

    setState(() {
      users[index]["status"] =
          users[index]["status"] == "Active"
              ? "Blocked"
              : "Active";
    });
  }
}