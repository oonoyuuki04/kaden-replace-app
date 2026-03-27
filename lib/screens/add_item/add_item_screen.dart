import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/constants.dart';
import '../../models/item.dart';
import '../../providers/auth_provider.dart';
import '../../providers/item_provider.dart';
import '../../services/notification_service.dart';

class AddItemScreen extends ConsumerStatefulWidget {
  const AddItemScreen({super.key});

  @override
  ConsumerState<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends ConsumerState<AddItemScreen> {
  String? _selectedCategory;
  String? _selectedMaker;
  DateTime? _lastReplacedDate;
  bool _showDetails = false;
  bool _saving = false;

  final _modelController = TextEditingController();
  final _cycleController = TextEditingController(text: '2');
  String _cycleUnit = 'ヶ月';

  @override
  void dispose() {
    _modelController.dispose();
    _cycleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'アイテム登録',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ElevatedButton(
              onPressed: _canSave && !_saving ? _save : null,
              child: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('保存'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        children: [
          // 必須セクション
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '必須',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '基本情報',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),

          // カテゴリ
          _buildLabel('カテゴリー'),
          const SizedBox(height: 4),
          _buildDropdown(
            value: _selectedCategory,
            hint: 'カテゴリーを選択',
            items: const ['浄水器', 'エアコン', '掃除機', '歯ブラシ', 'プリンター', 'その他'],
            onChanged: (v) => setState(() => _selectedCategory = v),
          ),
          const SizedBox(height: AppConstants.spacingMd),

          // メーカー
          _buildLabel('メーカー'),
          const SizedBox(height: 4),
          _buildDropdown(
            value: _selectedMaker,
            hint: 'メーカーを選択',
            items: const [
              'BRITA',
              'Panasonic',
              'SHARP',
              'ダイキン',
              'フィリップス',
              'Canon',
              'その他'
            ],
            onChanged: (v) => setState(() => _selectedMaker = v),
          ),
          const SizedBox(height: AppConstants.spacingMd),

          // 前回の交換日
          _buildLabel('前回の交換日'),
          const SizedBox(height: 4),
          InkWell(
            onTap: _pickDate,
            borderRadius: BorderRadius.circular(AppConstants.radiusButton),
            child: InputDecorator(
              decoration: const InputDecoration(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _lastReplacedDate != null
                        ? '${_lastReplacedDate!.year}/${_lastReplacedDate!.month.toString().padLeft(2, '0')}/${_lastReplacedDate!.day.toString().padLeft(2, '0')}'
                        : '日付を選択',
                    style: TextStyle(
                      color: _lastReplacedDate != null
                          ? null
                          : const Color(0xFFBDBDBD),
                    ),
                  ),
                  const Icon(Icons.calendar_today, size: 20),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppConstants.spacingLg),

          // 詳細設定（折りたたみ）
          InkWell(
            onTap: () => setState(() => _showDetails = !_showDetails),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.08),
                borderRadius:
                    BorderRadius.circular(AppConstants.radiusButton),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.settings_suggest,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '詳細設定',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _showDetails ? Icons.expand_less : Icons.expand_more,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),

          if (_showDetails) ...[
            const SizedBox(height: AppConstants.spacingMd),

            // 製品名・型番
            _buildLabel('製品名・型番'),
            const SizedBox(height: 4),
            TextField(
              controller: _modelController,
              decoration: const InputDecoration(
                hintText: '例: Maxtra+',
              ),
            ),
            const SizedBox(height: AppConstants.spacingMd),

            // 交換サイクル
            _buildLabel('交換サイクル'),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _cycleController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: _buildDropdown(
                    value: _cycleUnit,
                    items: const ['日', '週', 'ヶ月', '年'],
                    onChanged: (v) {
                      if (v != null) setState(() => _cycleUnit = v);
                    },
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: AppConstants.spacingXxl * 2),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: Color(0xFF757575),
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    String? hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      // ignore: deprecated_member_use
      value: value,
      hint: hint != null ? Text(hint) : null,
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: onChanged,
      decoration: const InputDecoration(),
    );
  }

  bool get _canSave =>
      _selectedCategory != null &&
      _selectedMaker != null &&
      _lastReplacedDate != null;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastReplacedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _lastReplacedDate = picked);
    }
  }

  Future<void> _save() async {
    final uid = ref.read(currentUidProvider);
    if (uid == null || !_canSave) return;

    setState(() => _saving = true);

    try {
      final cycleValue = int.tryParse(_cycleController.text) ?? 2;
      final cycleUnit = CycleUnit.fromString(_cycleUnit);
      final cycleDays = Item.approximateCycleDays(cycleValue, cycleUnit);
      final nextReplaceAt = Item.calculateNextReplaceAt(
        _lastReplacedDate!,
        cycleValue,
        cycleUnit,
      );

      final now = DateTime.now();
      final item = Item(
        id: '',
        categoryId: _selectedCategory!,
        categoryName: _selectedCategory!,
        makerName: _selectedMaker!,
        productName: _modelController.text.isNotEmpty
            ? _modelController.text
            : null,
        cycleDays: cycleDays,
        cycleValue: cycleValue,
        cycleUnit: cycleUnit,
        lastReplacedAt: _lastReplacedDate!,
        nextReplaceAt: nextReplaceAt,
        createdAt: now,
        updatedAt: now,
      );

      final itemId = await ref.read(itemRepositoryProvider).addItem(uid, item);

      // 通知スケジュール
      final savedItem = Item(
        id: itemId,
        categoryId: item.categoryId,
        categoryName: item.categoryName,
        makerName: item.makerName,
        productName: item.productName,
        cycleDays: item.cycleDays,
        cycleValue: item.cycleValue,
        cycleUnit: item.cycleUnit,
        lastReplacedAt: item.lastReplacedAt,
        nextReplaceAt: item.nextReplaceAt,
        createdAt: item.createdAt,
        updatedAt: item.updatedAt,
      );
      await NotificationService().scheduleItemReminders(savedItem);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('アイテムを登録しました')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存に失敗しました: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
