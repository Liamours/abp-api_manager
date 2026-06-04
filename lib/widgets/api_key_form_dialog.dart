import 'package:flutter/material.dart';

import '../controllers/api_key_controller.dart';
import '../models/api_key_entry.dart';

class ApiKeyFormData {
  const ApiKeyFormData({required this.name, required this.apiKey});

  final String name;
  final String apiKey;
}

class ApiKeyFormDialog extends StatefulWidget {
  const ApiKeyFormDialog({super.key, required this.controller, this.entry});

  final ApiKeyController controller;
  final ApiKeyEntry? entry;

  @override
  State<ApiKeyFormDialog> createState() => _ApiKeyFormDialogState();
}

class _ApiKeyFormDialogState extends State<ApiKeyFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _apiKeyController;
  bool _isApiKeyVisible = false;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.entry?.name);
    _apiKeyController = TextEditingController(text: widget.entry?.apiKey);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      ApiKeyFormData(
        name: _nameController.text.trim(),
        apiKey: _apiKeyController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit API key' : 'Add API key'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'Example: OpenAI Demo',
                ),
                validator: (value) => widget.controller.validateName(
                  value ?? '',
                  excludingId: widget.entry?.id,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _apiKeyController,
                obscureText: !_isApiKeyVisible,
                autocorrect: false,
                enableSuggestions: false,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'API key',
                  suffixIcon: IconButton(
                    tooltip: _isApiKeyVisible ? 'Hide API key' : 'Show API key',
                    onPressed: () {
                      setState(() {
                        _isApiKeyVisible = !_isApiKeyVisible;
                      });
                    },
                    icon: Icon(
                      _isApiKeyVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
                validator: (value) =>
                    widget.controller.validateApiKey(value ?? ''),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
