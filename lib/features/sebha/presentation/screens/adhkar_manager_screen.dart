import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/dhikr_entry.dart';
import '../controller/sebha_controller.dart';
import '../controller/sebha_ui_state.dart';
import '../providers/sebha_providers.dart';
import '../widgets/app_backdrop.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_icons.dart';

/// Where the owner shapes the list: add a dhikr, rename one, give any dhikr its
/// own count, delete one, and drag the whole list into the order they want.
class AdhkarManagerScreen extends ConsumerWidget {
  const AdhkarManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SebhaUiState ui = ref.watch(sebhaControllerProvider);
    final SebhaController controller =
        ref.read(sebhaControllerProvider.notifier);
    final EdgeInsets safe = MediaQuery.paddingOf(context);

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: AppBackdrop()),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(
                top: safe.top + 8,
                bottom: safe.bottom + 12,
                left: 18,
                right: 18,
              ),
              child: Column(
                children: <Widget>[
                  _Header(
                    onBack: () => Navigator.of(context).pop(),
                    onRestore: () => _restoreOriginal(context, controller),
                  ),
                  const SizedBox(height: 2),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      AppStrings.manageHint,
                      style: TextStyle(
                        fontFamily: AppFonts.cairo,
                        fontSize: 11,
                        color: AppColors.creamFaint,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      padding: const EdgeInsets.only(bottom: 8),
                      itemCount: ui.entries.length,
                      onReorderItem: controller.reorderDhikr,
                      proxyDecorator: (
                        Widget child,
                        int index,
                        Animation<double> animation,
                      ) =>
                          Material(
                        color: Colors.transparent,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 1, end: 1.02)
                              .animate(animation),
                          child: child,
                        ),
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final DhikrEntry entry = ui.entries[index];
                        return Padding(
                          key: ValueKey<String>(entry.id),
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _EntryTile(
                            entry: entry,
                            index: index,
                            canDelete:
                                entry.isCustom && ui.entries.length > 1,
                            onEdit: () => _openForm(context, ref, entry: entry),
                            onDelete: () => _delete(context, controller, entry),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  GoldButton(
                    label: AppStrings.addDhikr,
                    onTap: () => _openForm(context, ref),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    DhikrEntry? entry,
  }) async {
    final _FormResult? result = await showModalBottomSheet<_FormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) => _DhikrForm(
        entry: entry,
        bottomInset: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
    );
    if (result == null) return;

    final SebhaController controller =
        ref.read(sebhaControllerProvider.notifier);
    if (entry == null) {
      await controller.addDhikr(
        name: result.name,
        text: result.text,
        count: result.count,
      );
    } else {
      await controller.updateDhikr(
        dhikrId: entry.id,
        name: result.name,
        text: entry.isCustom ? result.text : null,
        count: result.count,
      );
    }
  }

  Future<void> _delete(
    BuildContext context,
    SebhaController controller,
    DhikrEntry entry,
  ) async {
    final bool confirmed = await _confirm(
      context,
      title: AppStrings.delete,
      message: entry.dhikr.name,
      confirmLabel: AppStrings.delete,
    );
    if (!confirmed) return;
    await controller.deleteDhikr(entry.id);
  }

  Future<void> _restoreOriginal(
    BuildContext context,
    SebhaController controller,
  ) async {
    final bool confirmed = await _confirm(
      context,
      title: AppStrings.restoreOriginal,
      message: AppStrings.manageDhikr,
      confirmLabel: AppStrings.restoreOriginal,
    );
    if (!confirmed) return;
    await controller.resetLibrary();
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack, required this.onRestore});

  final VoidCallback onBack;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        IconTile(
          semanticLabel: AppStrings.back,
          onTap: onBack,
          child: const BackIcon(color: Color(0xD1F7F0E4)),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            AppStrings.manageDhikr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppFonts.cairo,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.cream,
            ),
          ),
        ),
        const SizedBox(width: 10),
        TextAction(label: AppStrings.restoreOriginal, onTap: onRestore),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.index,
    required this.canDelete,
    required this.onEdit,
    required this.onDelete,
  });

  final DhikrEntry entry;
  final int index;
  final bool canDelete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 10, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        color: AppColors.creamWash,
      ),
      child: Row(
        children: <Widget>[
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: GripIcon(color: Color(0x66F7F0E4)),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  entry.dhikr.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppFonts.cairo,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cream,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.dhikr.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppFonts.amiri,
                    fontSize: 16,
                    height: 1.6,
                    color: AppColors.goldHigh,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${AppStrings.countOf('${entry.count}')}'
                  '${entry.isCustom ? ' · ${AppStrings.customBadge}' : ''}'
                  '${entry.dhikr.hasAudio ? '' : ' · ${AppStrings.noAudioForCustom}'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppFonts.cairo,
                    fontSize: 10.5,
                    color: AppColors.creamFaint,
                  ),
                ),
              ],
            ),
          ),
          TextAction(label: AppStrings.edit, onTap: onEdit),
          // Only a dhikr the owner added can be taken out of the list.
          if (entry.isCustom)
            TextAction(
              label: AppStrings.delete,
              onTap: canDelete ? onDelete : null,
              color: const Color(0xFFB97A72),
            ),
        ],
      ),
    );
  }
}

class _FormResult {
  const _FormResult({
    required this.name,
    required this.text,
    required this.count,
  });

  final String name;
  final String text;
  final int count;
}

/// The form behind «إضافة ذكر» and «تعديل».
class _DhikrForm extends StatefulWidget {
  const _DhikrForm({required this.entry, required this.bottomInset});

  final DhikrEntry? entry;
  final double bottomInset;

  @override
  State<_DhikrForm> createState() => _DhikrFormState();
}

class _DhikrFormState extends State<_DhikrForm> {
  late final TextEditingController _name =
      TextEditingController(text: widget.entry?.dhikr.name ?? '');
  late final TextEditingController _text = TextEditingController(
    text: widget.entry?.dhikr.isCustom == true ? widget.entry!.dhikr.text : '',
  );
  late final TextEditingController _count = TextEditingController(
    text: '${widget.entry?.count ?? 33}',
  );

  String? _error;

  bool get _isCustom => widget.entry == null || widget.entry!.isCustom;

  @override
  void dispose() {
    _name.dispose();
    _text.dispose();
    _count.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _name.text.trim();
    final String text = _text.text.trim();
    final int? count = int.tryParse(_count.text.trim());

    if (name.isEmpty) {
      setState(() => _error = AppStrings.nameRequired);
      return;
    }
    if (_isCustom && text.isEmpty) {
      setState(() => _error = AppStrings.textRequired);
      return;
    }
    if (count == null || count < 1) {
      setState(() => _error = AppStrings.countInvalid);
      return;
    }

    Navigator.of(context).pop(
      _FormResult(
        name: name,
        text: text.isEmpty ? widget.entry?.dhikr.text ?? '' : text,
        count: count,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool adding = widget.entry == null;

    return Padding(
      padding: EdgeInsets.only(bottom: widget.bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          border: Border(top: BorderSide(color: Color(0x1FF7F0E4))),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[AppColors.sheetTop, AppColors.sheetBottom],
            stops: <double>[0, 0.7],
          ),
        ),
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(top: 6, bottom: 14),
                decoration: BoxDecoration(
                  color: const Color(0x2EF7F0E4),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Text(
              adding ? AppStrings.newDhikrTitle : AppStrings.editDhikrTitle,
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontFamily: AppFonts.cairo,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.cream,
              ),
            ),
            const SizedBox(height: 14),
            _Field(
              controller: _name,
              label: AppStrings.nameLabel,
              textInputAction: TextInputAction.next,
            ),
            if (_isCustom) ...<Widget>[
              const SizedBox(height: 10),
              _Field(
                controller: _text,
                label: AppStrings.textLabel,
                maxLines: 3,
                style: const TextStyle(
                  fontFamily: AppFonts.amiri,
                  fontSize: 17,
                  height: 1.7,
                  color: AppColors.goldHigh,
                ),
              ),
            ],
            const SizedBox(height: 10),
            _Field(
              controller: _count,
              label: AppStrings.countLabel,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              onSubmitted: (_) => _save(),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 11.5,
                  color: Color(0xFFC98B82),
                ),
              ),
            ],
            const SizedBox(height: 18),
            GoldButton(label: AppStrings.save, onTap: _save),
            const SizedBox(height: 8),
            OutlineButton(
              label: AppStrings.cancel,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.maxLines = 1,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.onSubmitted,
    this.style,
  });

  final TextEditingController controller;
  final String label;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      cursorColor: AppColors.gold,
      style: style ??
          const TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: 14,
            color: AppColors.cream,
          ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: AppFonts.cairo,
          fontSize: 12,
          color: AppColors.creamFaint,
        ),
        filled: true,
        fillColor: AppColors.creamWash,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0x42E7C583)),
        ),
      ),
    );
  }
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final bool? answer = await showDialog<bool>(
    context: context,
    barrierColor: AppColors.backdrop,
    builder: (BuildContext dialogContext) => Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0x33E7C583)),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[AppColors.cardTop, AppColors.cardBottom],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cream,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 12,
                  height: 1.7,
                  color: AppColors.creamFaint,
                ),
              ),
              const SizedBox(height: 18),
              GoldButton(
                label: confirmLabel,
                onTap: () => Navigator.of(dialogContext).pop(true),
              ),
              const SizedBox(height: 8),
              OutlineButton(
                label: AppStrings.cancel,
                onTap: () => Navigator.of(dialogContext).pop(false),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return answer ?? false;
}
