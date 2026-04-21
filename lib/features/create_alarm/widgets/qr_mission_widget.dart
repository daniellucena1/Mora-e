import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class QrMissionWidget extends StatelessWidget {
  final String? qrCode;
  final VoidCallback onAssign;
  final VoidCallback? onClear;

  const QrMissionWidget({
    super.key,
    required this.qrCode,
    required this.onAssign,
    this.onClear,
  });

  bool get _hasCode => qrCode != null && qrCode!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.green,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.qr_code_2, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'QR Wake-up Mission',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  _hasCode
                      ? 'Código atribuído'
                      : 'Escaneie um código para dispensar',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (_hasCode && onClear != null)
            IconButton(
              icon: const Icon(Icons.close, color: AppColors.textSecondary),
              onPressed: onClear,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onAssign,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _hasCode ? 'Trocar' : 'Assign',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
