import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:prosis_pro/core/locale_controller.dart';
import 'package:prosis_pro/l10n/l10n_extensions.dart';
import 'package:prosis_pro/theme/app_theme.dart';

Future<void> showDashboardLanguageSheet(BuildContext context) {
  final selectedCode = LocaleController.instance.selectionCode;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l = sheetContext.l10n;
      final options = <({String code, String label})>[
        (code: 'system', label: l.settingsLanguageSystem),
        (code: 'en', label: l.settingsLanguageEnglish),
        (code: 'es', label: 'Spanish (Espanol)'),
        (code: 'fr', label: 'French (Francais)'),
        (code: 'nl', label: 'Dutch (Nederlands)'),
        (code: 'da', label: 'Danish (Dansk)'),
        (code: 'de', label: 'German (Deutsch)'),
        (code: 'it', label: 'Italian (Italiano)'),
        (code: 'sv', label: 'Swedish (Svenska)'),
      ];
      return Container(
        decoration: const BoxDecoration(
          color: AppTheme.primaryBlue,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(5),
            topRight: Radius.circular(5),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const FaIcon(
                      FontAwesomeIcons.language,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    l.settingsSelectLanguageTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Container(
              color: Colors.white,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.45,
              ),
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final opt = options[index];
                  return _LanguageOptionTile(
                    code: opt.code,
                    label: opt.label,
                    isSelected: selectedCode == opt.code,
                    onTap: () async {
                      await LocaleController.instance.setSelectionCode(
                        opt.code,
                      );
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext);
                      }
                    },
                  );
                },
              ),
            ),
            Container(
              color: Colors.white,
              height: MediaQuery.paddingOf(sheetContext).bottom + 16,
            ),
          ],
        ),
      );
    },
  );
}

class _LanguageOptionTile extends StatelessWidget {
  final String code;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOptionTile({
    required this.code,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primaryBlue.withValues(alpha: 0.08)
                : Colors.transparent,
            border: Border(
              left: BorderSide(
                color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
                width: 4,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryBlue.withValues(alpha: 0.15)
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Center(
                  child: code == 'system'
                      ? FaIcon(
                          FontAwesomeIcons.gears,
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : Colors.grey[600],
                          size: 18,
                        )
                      : Text(
                          code.toUpperCase(),
                          style: TextStyle(
                            color: isSelected
                                ? AppTheme.primaryBlue
                                : Colors.grey[600],
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? AppTheme.primaryBlue : Colors.black87,
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
