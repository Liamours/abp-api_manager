import 'package:flutter/material.dart';

import 'app.dart';
import 'services/secure_storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ApiKeyManagerApp(storage: SecureStorageService()));
}
