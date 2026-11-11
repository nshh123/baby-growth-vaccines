import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/child_provider.dart';
import '../../providers/caregiver_provider.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';

class CoparentSharingScreen extends StatefulWidget {
  const CoparentSharingScreen({super.key});

  @override
  State<CoparentSharingScreen> createState() => _CoparentSharingScreenState();
}

class _CoparentSharingScreenState extends State<CoparentSharingScreen> {
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  String _selectedRole = 'Father';
  String _selectedPermission = 'Editor';

  final List<String> _roles = ['Mother', 'Father', 'Grandparent', 'Guardian', 'Pediatrician'];
  final List<String> _permissions = ['Editor', 'Viewer'];

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _showInviteDialog(BuildContext context, String childId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Invite Caregiver / Co-Parent',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Caregiver Name *',
                  hintText: 'e.g. Keza Diane',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address *',
                  hintText: 'e.g. partner@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedRole,
                      decoration: const InputDecoration(labelText: 'Relationship'),
                      items: _roles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                      onChanged: (val) {
                        if (val != null) setSheetState(() => _selectedRole = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedPermission,
                      decoration: const InputDecoration(labelText: 'Access Level'),
                      items: _permissions.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                      onChanged: (val) {
                        if (val != null) setSheetState(() => _selectedPermission = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_nameController.text.trim().isEmpty || _emailController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill all required fields')),
                    );
                    return;
                  }
                  context.read<CaregiverProvider>().inviteCaregiver(
                        childId: childId,
                        name: _nameController.text.trim(),
                        email: _emailController.text.trim(),
                        role: _selectedRole,
                        permission: _selectedPermission,
                      );
                  _nameController.clear();
                  _emailController.clear();
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Invitation sent! Caregiver added.'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
                child: const Text('Send Invitation & Link Access'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final childProvider = context.watch<ChildProvider>();
    final caregiverProvider = context.watch<CaregiverProvider>();
    final activeChild = childProvider.activeChild;

    if (activeChild == null) {
      return const Scaffold(
        body: EmptyStateWidget(
          icon: Icons.group_outlined,
          title: 'No Child Profile',
          description: 'Add a child profile to manage shared family access.',
        ),
      );
    }

    if (caregiverProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Co-Parent & Family Sharing')),
        body: const Padding(
          padding: EdgeInsets.all(16.0),
          child: ShimmerListPlaceholder(count: 3),
        ),
      );
    }

    if (caregiverProvider.errorMessage != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Co-Parent & Family Sharing')),
        body: ErrorStateWidget(
          message: caregiverProvider.errorMessage!,
          onRetry: () => caregiverProvider.loadCaregivers(activeChild.id),
        ),
      );
    }

    final caregivers = caregiverProvider.caregivers;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Co-Parent & Family Sharing',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Share Code Card
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.cardBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.qr_code_scanner_rounded, size: 36, color: AppColors.primary),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${activeChild.name}\'s Family Sync Code',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Share this code or scan with another parent\'s app to sync records in real-time.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary, width: 1.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            activeChild.shareCode,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2.5,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(width: 14),
                          IconButton(
                            icon: const Icon(Icons.copy_rounded, color: AppColors.primary),
                            tooltip: 'Copy Code',
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: activeChild.shareCode));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Family share code copied!')),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Active Caregivers Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Connected Caregivers',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: () => _showInviteDialog(context, activeChild.id),
                  icon: const Icon(Icons.person_add_alt_1, size: 18),
                  label: const Text('Invite'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Caregivers List
            if (caregivers.isEmpty)
              const EmptyStateWidget(
                icon: Icons.people_outline,
                title: 'No Linked Caregivers',
                description: 'Invite a co-parent or pediatric guardian to share baby records.',
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: caregivers.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final cg = caregivers[index];
                  final dateFormat = DateFormat('dd MMM yyyy');

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.cardBorder),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: cg.isCurrentUser
                                ? AppColors.primarySoft
                                : AppColors.secondarySoft,
                            child: Text(
                              cg.name.substring(0, 1),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: cg.isCurrentUser
                                    ? AppColors.primary
                                    : AppColors.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      cg.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (cg.isCurrentUser) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.primarySoft,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Text(
                                          'YOU',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primaryDark,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${cg.role} • ${cg.permission} • Joined ${dateFormat.format(cg.joinedAt)}',
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (!cg.isCurrentUser)
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: AppColors.lateRed, size: 20),
                              tooltip: 'Revoke Access',
                              onPressed: () {
                                caregiverProvider.removeCaregiver(cg.id, activeChild.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Caregiver access revoked.')),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
