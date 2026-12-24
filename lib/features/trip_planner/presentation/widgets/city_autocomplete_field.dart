import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';

class CityAutocompleteField extends StatefulWidget {
  const CityAutocompleteField({
    required this.label,
    required this.hint,
    required this.cities,
    required this.selectedCity,
    required this.onSelected,
    super.key,
  });

  final String label;
  final String hint;
  final List<String> cities;
  final String? selectedCity;
  final ValueChanged<String?> onSelected;

  @override
  State<CityAutocompleteField> createState() => _CityAutocompleteFieldState();
}

class _CityAutocompleteFieldState extends State<CityAutocompleteField> {
  TextEditingController? _textController;

  @override
  void didUpdateWidget(covariant CityAutocompleteField oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update the text when a city is selected externally,
    // for example, from the destination carousel.
    //
    // Do not clear the text when selectedCity becomes null:
    // that can happen while the user is typing a search query.
    if (widget.selectedCity != null &&
        oldWidget.selectedCity != widget.selectedCity) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final controller = _textController;
        if (controller != null && controller.text != widget.selectedCity) {
          controller.value = TextEditingValue(
            text: widget.selectedCity!,
            selection: TextSelection.collapsed(
              offset: widget.selectedCity!.length,
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      initialValue: TextEditingValue(text: widget.selectedCity ?? ''),
      displayStringForOption: (option) => option,
      optionsBuilder: (value) {
        final query = value.text.trim().toLowerCase();

        if (query.isEmpty) {
          return widget.cities;
        }

        return widget.cities.where(
          (city) => city.toLowerCase().contains(query),
        );
      },
      onSelected: (city) {
        FocusScope.of(context).unfocus();
        widget.onSelected(city);
      },
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        _textController = controller;

        return ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, child) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: widget.label,
                hintText: widget.hint,
                prefixIcon: const Icon(Icons.location_city_outlined),
                suffixIcon: value.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: AppStrings.clearFieldTooltip(widget.label),
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          controller.clear();
                          widget.onSelected(null);
                        },
                      ),
              ),
              onChanged: (_) {
                if (widget.selectedCity != null) {
                  widget.onSelected(null);
                }
              },
              onSubmitted: (_) => onFieldSubmitted(),
            );
          },
        );
      },
      optionsViewBuilder: (context, onSelectedOption, options) {
        final optionsList = options.toList(growable: false);

        final availableWidth = MediaQuery.sizeOf(context).width - 32;
        final popupWidth = availableWidth.clamp(0.0, 360.0);

        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 220, maxWidth: popupWidth),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: optionsList.length,
                itemBuilder: (context, index) {
                  final option = optionsList[index];

                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.place_outlined),
                    title: Text(
                      option,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => onSelectedOption(option),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
