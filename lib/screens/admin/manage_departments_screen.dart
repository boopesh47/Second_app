import 'package:flutter/material.dart';
import '../../models/department_model.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import '../../utilities/validators.dart';
import '../../widgets/state_widgets.dart';

class ManageDepartmentsScreen extends StatelessWidget {
  const ManageDepartmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Departments'),
        actions: [
          IconButton(
            tooltip: 'Seed defaults',
            icon: const Icon(Icons.auto_fix_high_outlined),
            onPressed: () async {
              await service.seedDefaultDepartments();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Default departments ensured.')));
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDeptDialog(context, service),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<DepartmentModel>>(
        stream: service.watchDepartments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
          if (snapshot.hasError) return ErrorStateView(message: 'Could not load departments. ');
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return EmptyStateView(
              icon: Icons.apartment_outlined,
              title: 'No departments yet',
              message: 'Add departments or tap the wand to create the default ones.',
              action: ElevatedButton.icon(onPressed: () => service.seedDefaultDepartments(), icon: const Icon(Icons.add), label: const Text('Add defaults')),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final d = items[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: d.isActive ? AppColors.primaryLight : Colors.grey.shade200,
                    child: Icon(Icons.apartment, color: d.isActive ? AppColors.primary : Colors.grey),
                  ),
                  title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(d.description.isEmpty ? 'No description' : d.description),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chip(
                        label: Text(d.isActive ? 'Active' : 'Inactive'),
                        backgroundColor: d.isActive ? Colors.green.shade50 : Colors.grey.shade200,
                        side: BorderSide.none,
                      ),
                      IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _showDeptDialog(context, service, dept: d)),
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

  void _showDeptDialog(BuildContext context, FirestoreService service, {DepartmentModel? dept}) {
    final nameController = TextEditingController(text: dept?.name ?? '');
    final descController = TextEditingController(text: dept?.description ?? '');
    bool isActive = dept?.isActive ?? true;
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(dept == null ? 'Add Department' : 'Edit Department'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: nameController, decoration: const InputDecoration(labelText: 'Department name'), validator: (v) => Validators.requiredField(v, fieldName: 'Name')),
                const SizedBox(height: 12),
                TextFormField(controller: descController, decoration: const InputDecoration(labelText: 'Description'), maxLines: 2),
                if (dept != null)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    value: isActive,
                    onChanged: (v) => setLocal(() => isActive = v),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                if (dept == null) {
                  await service.addDepartment(name: nameController.text, description: descController.text);
                } else {
                  await service.updateDepartment(dept.id, name: nameController.text, description: descController.text, isActive: isActive);
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
