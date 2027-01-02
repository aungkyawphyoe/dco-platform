import 'package:dco_mobile/core/theme/dco_tokens.dart';
import 'package:dco_mobile/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/document.dart';
import 'document_follow_up.dart';

class DocumentInfoBar extends StatelessWidget {
  const DocumentInfoBar({super.key, required this.document, this.onRenew});
  final VoidCallback? onRenew;

  final Document document;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final s = AppLocalizations.of(context)!;
    return Container(
      padding: EdgeInsets.all(tokens.space.s4),
      decoration: BoxDecoration(
        color: tokens.background.card,
        border: Border(top: BorderSide(color: tokens.border.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (document.expiresOn != null) ...[
            Row(
              children: [
                Expanded(
                  child: _InfoRow(
                    label: s.documentFormExpiryDate,
                    value: MaterialLocalizations.of(context)
                        .formatMediumDate(document.expiresOn!),
                  ),
                ),
                if (onRenew != null)
                  TextButton(
                    key: const Key('document-renew'),
                    onPressed: onRenew,
                    child: Text(s.documentRenewAction),
                  ),
              ],
            ),
            if (onRenew != null) DocumentFollowUp(document: document),
            SizedBox(height: tokens.space.s2),
          ],
          _InfoRow(
            label: s.documentInfoCategory,
            value: _categoryLabel(document.category, s),
          ),
          SizedBox(height: tokens.space.s2),
          _InfoRow(
            label: s.documentInfoAdded,
            value: _formatDate(document.createdAt),
          ),
          if (document.notes != null && document.notes!.isNotEmpty) ...[
            SizedBox(height: tokens.space.s2),
            _InfoRow(label: s.documentInfoNotes, value: document.notes!),
          ],
          SizedBox(height: tokens.space.s2),
          _InfoRow(
            label: s.documentInfoStatus,
            value: document.isSynced
                ? s.documentStatusSynced
                : s.documentStatusQueued,
            valueColor: document.isSynced
                ? tokens.status.successFg
                : tokens.feedback.queuedSync,
          ),
        ],
      ),
    );
  }

  String _categoryLabel(DocumentCategory category, AppLocalizations s) =>
      switch (category) {
        DocumentCategory.insurance => s.documentCategoryInsurance,
        DocumentCategory.registration => s.documentCategoryRegistration,
        DocumentCategory.invoice => s.documentCategoryInvoice,
        DocumentCategory.warranty => s.documentCategoryWarranty,
        DocumentCategory.receipt => s.documentCategoryReceipt,
        DocumentCategory.other => s.documentCategoryOther,
      };

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text.rich(
      TextSpan(
        text: '$label: ',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: tokens.text.caption),
        children: [
          TextSpan(
            text: value,
            style: TextStyle(color: valueColor ?? tokens.text.primary),
          ),
        ],
      ),
    );
  }
}
