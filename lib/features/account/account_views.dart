import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../data/menu.dart';
import 'account_view_model.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AccountViewModel>();
    final profile = vm.profile;
    return ListView(
      padding: const EdgeInsets.only(bottom: 52),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 38,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: AppColors.primary, size: 42),
              ),
              const SizedBox(height: 8),
              Text(
                profile.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in [
                ('Name', profile.name),
                ('Email', profile.email),
                ('Delivery address', profile.address),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: InputDecorator(
                    decoration: InputDecoration(labelText: row.$1),
                    child: Text(row.$2.isEmpty ? 'Not set' : row.$2),
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.credit_card),
                title: const Text('Payment details'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Payment details'),
                    content: Text(
                      'Preferred demo method: ${vm.repo.payment}. You can change this at checkout.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Order history'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('Order history')),
                      body: vm.history.isEmpty
                          ? const Center(
                              child: Text('Your first order will appear here.'),
                            )
                          : ListView(
                              children: [
                                for (final order in vm.history)
                                  ListTile(
                                    title: Text('Order #${order.number}'),
                                    subtitle: Text(
                                      '${order.meal}\n${order.payment}',
                                    ),
                                    trailing: Text(money(order.total)),
                                  ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const EditProfileView(),
                  ),
                ),
                child: const Text('Edit profile'),
              ),
              if (profile.name != 'Guest' || profile.email.isNotEmpty)
                TextButton(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Log out of this profile?'),
                        content: const Text(
                          'Your profile details will be cleared. Orders and favorites stay on this device.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Log out'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) await vm.signOut();
                  },
                  child: const Text('Log out'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});
  @override
  State<EditProfileView> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfileView> {
  final form = GlobalKey<FormState>();
  late final profile = context.read<AccountViewModel>().profile;
  late String name = profile.name,
      email = profile.email,
      address = profile.address;
  bool saving = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit profile')),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          TextFormField(
            initialValue: name,
            onSaved: (v) => name = v!.trim(),
            decoration: const InputDecoration(labelText: 'Name'),
            validator: (v) => v!.trim().isEmpty ? 'Enter your name' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: email,
            onSaved: (v) => email = v!.trim(),
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (v) =>
                v!.isNotEmpty &&
                    !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())
                ? 'Enter a valid email address'
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: address,
            onSaved: (v) => address = v!.trim(),
            decoration: const InputDecoration(labelText: 'Delivery address'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: saving
                ? null
                : () async {
                    if (!form.currentState!.validate()) return;
                    form.currentState!.save();
                    setState(() => saving = true);
                    try {
                      await context.read<AccountViewModel>().save((
                        name: name,
                        email: email,
                        address: address,
                      ));
                      if (context.mounted) Navigator.pop(context);
                    } catch (_) {
                      if (mounted) {
                        setState(() => saving = false);
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not save your profile.'),
                          ),
                        );
                      }
                    }
                  },
            child: const Text('Save changes'),
          ),
        ],
      ),
    ),
  );
}

class ChatView extends StatefulWidget {
  const ChatView({super.key});
  @override
  State<ChatView> createState() => _ChatState();
}

class _ChatState extends State<ChatView> {
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ChatViewModel>();
    void send() {
      vm.send(input.text);
      input.clear();
    }

    return Column(
      children: [
        const ListTile(
          leading: CircleAvatar(child: Icon(Icons.support_agent)),
          title: Text('Foodgo support'),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            reverse: true,
            padding: const EdgeInsets.all(16),
            itemCount: vm.messages.length,
            itemBuilder: (_, index) {
              final message = vm.messages[vm.messages.length - 1 - index];
              return Align(
                alignment: message.user
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 280),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: message.user
                        ? AppColors.primary
                        : const Color(0xFFF4F1F1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    message.body,
                    style: TextStyle(
                      color: message.user
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 34),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: input,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => send(),
                  decoration: const InputDecoration(
                    hintText: 'Type a message…',
                  ),
                ),
              ),
              IconButton.filled(
                onPressed: send,
                tooltip: 'Send message',
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
