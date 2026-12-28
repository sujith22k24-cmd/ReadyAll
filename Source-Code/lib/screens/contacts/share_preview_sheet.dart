import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/trusted_contact.dart';
import '../../services/readyall_api_service.dart';
import '../../state/readyall_controller.dart';

/// Preview sheet enforcing explicit consent before recording & copying a share brief.
class SharePreviewSheet extends StatefulWidget {
  const SharePreviewSheet({
    super.key,
    required this.controller,
    required this.contact,
  });

  final ReadyAllController controller;
  final TrustedContact contact;

  @override
  State<SharePreviewSheet> createState() => _SharePreviewSheetState();
}

class _SharePreviewSheetState extends State<SharePreviewSheet> {
  SharePreviewPayload? _preview;
  bool _loading = true;
  bool _consentChecked = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  Future<void> _loadPreview() async {
    final SharePreviewPayload? data =
        await widget.controller.fetchSharePreview(widget.contact.id);
    if (mounted) {
      setState(() {
        _preview = data;
        _loading = false;
      });
    }
  }

  Future<void> _confirmAndCopy() async {
    if (!_consentChecked) return;
    setState(() => _submitting = true);
    final SharePreviewPayload? recorded =
        await widget.controller.confirmAndRecordShare(widget.contact.id);
    if (recorded != null) {
      await Clipboard.setData(ClipboardData(text: recorded.summaryText));
      if (mounted) {
        final bool isLocal = widget.controller.isDevBypassActive;
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isLocal
                  ? 'Preview copied to clipboard for ${widget.contact.name} (local dev mode — sign in to save share history).'
                  : 'Share recorded & copied to clipboard for ${widget.contact.name}.',
            ),
          ),
        );
      }
    } else if (mounted) {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Share Preview — ${widget.contact.name}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_preview == null)
              Text(
                widget.controller.errorMessage ?? 'Could not generate preview.',
              )
            else ...<Widget>[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _preview!.includedFields
                    .map((String f) => Chip(label: Text(f)))
                    .toList(),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: SelectableText(
                    _preview!.summaryText,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _consentChecked,
                title: Text(
                  'I consent to sharing the exact details above with ${widget.contact.name}.',
                ),
                onChanged: (bool? v) =>
                    setState(() => _consentChecked = v ?? false),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed:
                    (_consentChecked && !_submitting) ? _confirmAndCopy : null,
                icon: const Icon(Icons.copy),
                label: Text(
                  _submitting
                      ? 'Preparing...'
                      : widget.controller.isDevBypassActive
                          ? 'Confirm Consent & Copy Brief (Local)'
                          : 'Confirm Consent & Copy Brief',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
