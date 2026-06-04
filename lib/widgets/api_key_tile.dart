import 'dart:math';

import 'package:flutter/material.dart';

import '../models/api_key_entry.dart';

class ApiKeyTile extends StatefulWidget {
  const ApiKeyTile({
    super.key,
    required this.entry,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  final ApiKeyEntry entry;
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<ApiKeyTile> createState() => _ApiKeyTileState();
}

class _ApiKeyTileState extends State<ApiKeyTile> {
  bool _isVisible = false;

  @override
  void didUpdateWidget(covariant ApiKeyTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry.apiKey != widget.entry.apiKey) {
      _isVisible = false;
    }
  }

  String get _displayValue {
    if (_isVisible) {
      return widget.entry.apiKey;
    }
    return List.filled(min(widget.entry.apiKey.length, 24), '*').join();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.entry.name,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _displayValue,
                    key: ValueKey('api-key-${widget.entry.id}'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF6B7280),
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: _isVisible ? 'Hide API key' : 'Show API key',
              onPressed: () {
                setState(() {
                  _isVisible = !_isVisible;
                });
              },
              icon: Icon(
                _isVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
            IconButton(
              tooltip: 'Copy API key',
              onPressed: widget.onCopy,
              icon: const Icon(Icons.copy_outlined),
            ),
            IconButton(
              tooltip: 'Edit API key',
              onPressed: widget.onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete API key',
              color: const Color(0xFFDC2626),
              onPressed: widget.onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}
