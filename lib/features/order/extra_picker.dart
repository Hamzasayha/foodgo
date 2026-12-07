import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/menu.dart';

class ExtraPicker extends StatelessWidget {
  const ExtraPicker({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.onToggle,
  });
  final String title;
  final Map<String, int> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  static const illustrations = {
    'Tomato': '🍅',
    'Onions': '🧅',
    'Pickles': '🥒',
    'Cheddar': '🧀',
    'Fries': '🍟',
    'Salad': '🥗',
    'Nuggets': '🍗',
  };
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final option in options.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Semantics(
                    button: true,
                    selected: selected.contains(option.key),
                    child: Material(
                      color: selected.contains(option.key)
                          ? const Color(0xFFFFECEE)
                          : const Color(0xFFF7F4F4),
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => onToggle(option.key),
                        child: SizedBox(
                          width: 96,
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(6),
                                child: Text(
                                  illustrations[option.key]!,
                                  style: const TextStyle(fontSize: 30),
                                ),
                              ),
                              Text(option.key),
                              const SizedBox(height: 4),
                              Container(
                                color: selected.contains(option.key)
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                                padding: const EdgeInsets.all(4),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Text(
                                      money(option.value),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Icon(
                                      selected.contains(option.key)
                                          ? Icons.check
                                          : Icons.add,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
