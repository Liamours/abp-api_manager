import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/api_key_controller.dart';
import '../models/api_key_entry.dart';
import '../services/api_key_storage.dart';
import '../widgets/api_key_form_dialog.dart';
import '../widgets/api_key_tile.dart';

class ApiKeyListScreen extends StatefulWidget {
  const ApiKeyListScreen({super.key, required this.storage});

  final ApiKeyStorage storage;

  @override
  State<ApiKeyListScreen> createState() => _ApiKeyListScreenState();
}

class _ApiKeyListScreenState extends State<ApiKeyListScreen> {
  late final ApiKeyController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ApiKeyController(storage: widget.storage);
    _controller.loadEntries();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openForm({ApiKeyEntry? entry}) async {
    final data = await showDialog<ApiKeyFormData>(
      context: context,
      builder: (context) =>
          ApiKeyFormDialog(controller: _controller, entry: entry),
    );
    if (data == null) {
      return;
    }

    try {
      if (entry == null) {
        await _controller.addEntry(name: data.name, apiKey: data.apiKey);
      } else {
        await _controller.updateEntry(
          entry: entry,
          name: data.name,
          apiKey: data.apiKey,
        );
      }
      _showMessage(entry == null ? 'API key added.' : 'API key updated.');
    } catch (_) {
      _showMessage('Could not save API key.');
    }
  }

  Future<void> _deleteEntry(ApiKeyEntry entry) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete API key?'),
        content: Text('Delete "${entry.name}" from secure storage?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) {
      return;
    }

    try {
      await _controller.deleteEntry(entry.id);
      _showMessage('API key deleted.');
    } catch (_) {
      _showMessage('Could not delete API key.');
    }
  }

  Future<void> _copyEntry(ApiKeyEntry entry) async {
    await Clipboard.setData(ClipboardData(text: entry.apiKey));
    _showMessage('API key copied.');
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('API Key Manager')),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, child) {
          if (_controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_controller.errorMessage != null) {
            return _ErrorState(
              message: _controller.errorMessage!,
              onRetry: _controller.loadEntries,
            );
          }
          if (_controller.entries.isEmpty) {
            return const _EmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: _controller.entries.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final entry = _controller.entries[index];
              return ApiKeyTile(
                entry: entry,
                onCopy: () => _copyEntry(entry),
                onEdit: () => _openForm(entry: entry),
                onDelete: () => _deleteEntry(entry),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        tooltip: 'Add API key',
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Add key'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.key_outlined, size: 48, color: Color(0xFF9CA3AF)),
          SizedBox(height: 16),
          Text('No API keys saved'),
          SizedBox(height: 4),
          Text(
            'Add a key to get started.',
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Color(0xFFDC2626)),
          const SizedBox(height: 16),
          Text(message),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
