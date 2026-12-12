import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../sebha/presentation/widgets/app_buttons.dart';
import '../../data/known_places.dart';
import '../../domain/entities/place.dart';
import '../providers/reminders_providers.dart';

/// The cities the prayer times can be calculated for, and the phone's own
/// position as one more choice.
///
/// The list is the whole answer to "where am I": a city he picks always works,
/// and the location row is an offer that can be refused without taking
/// anything away.
class PlacePickerSheet extends ConsumerStatefulWidget {
  const PlacePickerSheet({super.key, required this.selected});

  final Place selected;

  @override
  ConsumerState<PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends ConsumerState<PlacePickerSheet> {
  bool _locating = false;

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    final Place? here = await ref.read(deviceLocationProvider).current();
    if (!mounted) return;
    setState(() => _locating = false);

    if (here == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.cardTop,
          content: Text(
            AppStrings.locationUnavailable,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: AppFonts.cairo,
              fontSize: 12.5,
              color: AppColors.cream,
            ),
          ),
        ),
      );
      return;
    }
    Navigator.of(context).pop(here);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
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
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    AppStrings.chooseCity,
                    style: TextStyle(
                      fontFamily: AppFonts.cairo,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cream,
                    ),
                  ),
                ),
                TextAction(
                  label: AppStrings.done,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _locating ? null : _useMyLocation,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x33E7C583)),
                  color: const Color(0x14E7C583),
                ),
                child: Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        AppStrings.useMyLocation,
                        style: TextStyle(
                          fontFamily: AppFonts.cairo,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.goldHigh,
                        ),
                      ),
                    ),
                    if (_locating)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.6,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppColors.gold),
                        ),
                      )
                    else
                      const Icon(Icons.place_outlined,
                          size: 16, color: AppColors.gold),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: KnownPlaces.all.length,
                itemBuilder: (BuildContext context, int index) {
                  final Place place = KnownPlaces.all[index];
                  final bool chosen = place.id == widget.selected.id;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(context).pop(place),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: chosen ? const Color(0x55E7C583) : AppColors.line,
                        ),
                        color: chosen
                            ? const Color(0x1FE7C583)
                            : AppColors.creamWash,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              place.name,
                              style: TextStyle(
                                fontFamily: AppFonts.cairo,
                                fontSize: 13,
                                fontWeight: chosen
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: chosen
                                    ? AppColors.goldHigh
                                    : AppColors.cream,
                              ),
                            ),
                          ),
                          if (chosen)
                            const Icon(Icons.check,
                                size: 15, color: AppColors.gold),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
