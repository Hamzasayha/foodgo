import 'package:flutter/foundation.dart';
import '../../data/local_repository.dart';

class AccountViewModel extends ChangeNotifier {
  AccountViewModel(this.repo);
  final LocalRepository repo;
  Profile get profile => repo.profile;
  List<Receipt> get history => repo.history.reversed.toList();
  Future<void> save(Profile value) async {
    if (!await repo.saveProfile(value)) {
      throw StateError('Could not save your profile');
    }
    notifyListeners();
  }

  Future<void> signOut() => save((name: 'Guest', email: '', address: ''));
}

typedef Message = ({bool user, String body});

class ChatViewModel extends ChangeNotifier {
  final List<Message> messages = [
    (user: false, body: 'Hi! How can I help you today?'),
  ];
  void send(String value) {
    final body = value.trim();
    if (body.isEmpty) return;
    messages.add((user: true, body: body));
    notifyListeners();
  }
}
