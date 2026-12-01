import 'package:material_ui/material_ui.dart';

import 'user.dart';

class UserCard extends StatelessWidget {
  const UserCard({super.key, required this.usrCreate});

  final UserCreate usrCreate;

  @override
  Widget build(BuildContext context) {
    final fields = {
      'ID': usrCreate.id ?? '-',
      'Name': usrCreate.name,
      'Job': usrCreate.job,
      'Created At': usrCreate.createdAt ?? '-',
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.lightBlue.shade200,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'POST • 201 Created',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (final field in fields.entries)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 90,
                  child: Text(
                    field.key,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(child: Text(': ${field.value}')),
              ],
            ),
        ],
      ),
    );
  }
}
