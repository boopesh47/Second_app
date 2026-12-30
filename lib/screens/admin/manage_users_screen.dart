import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/department_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../theme/app_colors.dart';
import '../../utilities/constants.dart';
import '../../utilities/helpers.dart';
import '../../utilities/validators.dart';
import '../../widgets/state_widgets.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final _service = FirestoreService();
  final _authService = AuthService();
  String _role = 'ALL';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthProvider>().profile;
    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateAuthorityDialog(context),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Authority'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              decoration: const InputDecoration(hintText: 'Search by name or email...', prefixIcon: Icon(Icons.search)),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                for (final r in const ['ALL', 'CITIZEN', 'AUTHORITY', 'ADMIN'])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(r == 'ALL' ? 'All roles' : Helpers.roleLabel(r)),
                      selected: _role == r,
                      onSelected: (_) => setState(() => _role = r),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<AppUser>>(
              stream: _service.watchAllUsers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();
                if (snapshot.hasError) return ErrorStateView(message: 'Could not load users. ${snapshot.error}');
                var users = snapshot.data ?? [];
                if (_role != 'ALL') users = users.where((u) => u.role == _role).toList();
                if (_query.isNotEmpty) {
                  users = users.where((u) => '${u.name} ${u.email}'.toLowerCase().contains(_query)).toList();
                }
                if (users.isEmpty) return const EmptyStateView(icon: Icons.people_outline, title: 'No users found', message: 'Try a different filter.');
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  itemBuilder: (context, i) {
                    final u = users[i];
                    final isMe = u.uid == me?.uid;
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: u.isActive ? AppColors.primaryLight : Colors.grey.shade200,
                          child: Text(u.name.isNotEmpty ? u.name[0].toUpperCase() : '?', style: TextStyle(color: u.isActive ? AppColors.primary : Colors.grey)),
                        ),
                        title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${u.email}\n${Helpers.roleLabel(u.role)}${u.departmentName != null ? ' â€¢ ${u.departmentName}' : ''}${!u.isActive ? ' â€¢ Deactivated' : ''}'),
                        isThreeLine: true,
                        trailing: isMe
                            ? const Chip(label: Text('You'))
                            : PopupMenuButton<String>(
                                onSelected: (v) => _handleAction(v, u),
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'role', child: Text('Change role / department')),
                                  PopupMenuItem(value: 'active', child: Text(u.isActive ? 'Deactivate' : 'Activate')),
                                ],
                              ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAction(String action, AppUser user) async {
    if (action == 'active') {
      await _service.setUserActive(user.uid, !user.isActive);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(user.isActive ? 'User deactivated.' : 'User activated.')));
      return;
    }
    if (action == 'role') {
      await _showRoleDialog(user);
    }
  }

  Future<void> _showRoleDialog(AppUser user) async {
    String role = user.role;
    String? deptId = user.departmentId;
    String? deptName = user.departmentName;
    final depts = await _service.watchDepartments().first;
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text('Manage ${user.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: AppConstants.roleCitizen, child: Text('Citizen')),
                  DropdownMenuItem(value: AppConstants.roleAuthority, child: Text('Authority')),
                  DropdownMenuItem(value: AppConstants.roleAdmin, child: Text('Admin')),
                ],
                onChanged: (v) => setLocal(() => role = v ?? role),
              ),
              const SizedBox(height: 12),
              if (role == AppConstants.roleAuthority)
                DropdownButtonFormField<String>(
                  value: deptId,
                  decoration: const InputDecoration(labelText: 'Department'),
                  items: [
                    const DropdownMenuItem<String>(value: null, child: Text('No department')),
                    ...depts.map((d) => DropdownMenuItem<String>(value: d.id, child: Text(d.name))),
                  ],
                  onChanged: (v) {
                    setLocal(() {
                      deptId = v;
                      deptName = () { final m = depts.where((d) => d.id == v).map((d) => d.name).toList(); return m.isNotEmpty ? m.first : null; }();
                    });
                  },
                ),
              const SizedBox(height: 8),
              const Text(
                'Role changes affect access. Only assign authority/admin to trusted users.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                await _service.updateUserRole(
                  uid: user.uid,
                  role: role,
                  departmentId: role == AppConstants.roleAuthority ? deptId : null,
                  departmentName: role == AppConstants.roleAuthority ? deptName : null,
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateAuthorityDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    String? deptId;
    String? deptName;
    final depts = await _service.watchDepartments().first;
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Create Authority Account'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full name'), validator: (v) => Validators.minLength(v, 2, fieldName: 'Name')),
                  const SizedBox(height: 10),
                  TextFormField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email'), validator: Validators.email),
                  const SizedBox(height: 10),
                  TextFormField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone (optional)'), validator: Validators.phone),
                  const SizedBox(height: 10),
                  TextFormField(controller: passCtrl, decoration: const InputDecoration(labelText: 'Temporary password'), validator: Validators.password),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: deptId,
                    decoration: const InputDecoration(labelText: 'Department'),
                    items: depts.map((d) => DropdownMenuItem<String>(value: d.id, child: Text(d.name))).toList(),
                    onChanged: (v) {
                      setLocal(() {
                        deptId = v;
                        deptName = () { final m = depts.where((d) => d.id == v).map((d) => d.name).toList(); return m.isNotEmpty ? m.first : null; }();
                      });
                    },
                    validator: (v) => v == null ? 'Select a department' : null,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'This creates a Firebase Auth account with the AUTHORITY role. Share the temporary password securely.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                try {
                  await _authService.createAuthorityAccount(
                    name: nameCtrl.text,
                    email: emailCtrl.text,
                    password: passCtrl.text,
                    phone: phoneCtrl.text,
                    departmentId: deptId,
                    departmentName: deptName,
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Authority account created.'), backgroundColor: AppColors.success));
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(Helpers.friendlyError(e)), backgroundColor: AppColors.error));
                  }
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}

