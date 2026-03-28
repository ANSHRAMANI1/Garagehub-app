import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:garage_hub/UI/common_widgets/common_app_bar.dart';
import 'package:garage_hub/UI/common_widgets/primary_action_button.dart';
import 'package:garage_hub/UI/screens/receptionist_screens/dropdown_settings_section/dropdown_settings_controller.dart';
import 'package:garage_hub/infrastructure/commons/constants/color_constants.dart';
import 'package:garage_hub/infrastructure/commons/constants/font_constant.dart';
import 'package:garage_hub/infrastructure/commons/screen_utils.dart';
import 'package:garage_hub/infrastructure/models/dropdown_config_model.dart';

class DropdownSettingsScreen extends GetView<DropdownSettingsController> {
  const DropdownSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DropdownSettingsController>(
      builder: (DropdownSettingsController controller) {
        return Scaffold(
          backgroundColor: ColorConstants.backgroundColor,
          appBar: CommonAppBar(
            title: 'Dropdown settings',
            onBack: Get.back,
          ),
          body: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    screenWidth * 0.05,
                    screenHeight * 0.015,
                    screenWidth * 0.05,
                    screenHeight * 0.02,
                  ),
                  children: DropdownConfigField.orderedKeys
                      .map(
                        (String key) => _SettingsSectionCard(
                          title: DropdownConfigField.labels[key] ?? key,
                          description:
                              DropdownConfigField.descriptions[key] ?? '',
                          options: controller.optionsFor(key),
                          onAdd: () => _showOptionEditor(
                            context,
                            title: 'Add ${DropdownConfigField.labels[key] ?? key}',
                            onSubmit: (String value) {
                              controller.addOrUpdateOption(key, value);
                            },
                          ),
                          onEdit: (String currentValue) => _showOptionEditor(
                            context,
                            title: 'Edit option',
                            initialValue: currentValue,
                            onSubmit: (String value) {
                              controller.addOrUpdateOption(
                                key,
                                value,
                                previousValue: currentValue,
                              );
                            },
                          ),
                          onRemove: (String value) => _confirmDeleteOption(
                            context,
                            title: DropdownConfigField.labels[key] ?? key,
                            value: value,
                            onConfirm: () {
                              controller.removeOption(key, value);
                            },
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  screenWidth * 0.05,
                  screenHeight * 0.005,
                  screenWidth * 0.05,
                  screenHeight * 0.03,
                ),
                child: PrimaryActionButton(
                  onPressed: () async {
                    final bool didSave = await controller.saveChanges();
                    if (!didSave) {
                      return;
                    }
                    Get.snackbar(
                      'Saved',
                      'Dropdown settings updated successfully.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                  text: 'Save changes',
                  backgroundColor: ColorConstants.primaryBtnColor,
                  textColor: ColorConstants.white,
                  borderRadius: 14,
                  isLoading: controller.isSaving,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showOptionEditor(
    BuildContext context, {
    required String title,
    String initialValue = '',
    required ValueChanged<String> onSubmit,
  }) async {
    final TextEditingController textController = TextEditingController(
      text: initialValue,
    );

    final String? value = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: textController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter option',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(textController.text.trim());
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    textController.dispose();

    if (value == null || value.trim().isEmpty) {
      return;
    }
    onSubmit(value.trim());
  }

  Future<void> _confirmDeleteOption(
    BuildContext context, {
    required String title,
    required String value,
    required VoidCallback onConfirm,
  }) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete option'),
          content: Text(
            'Delete "$value" from $title?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      onConfirm();
    }
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.title,
    required this.description,
    required this.options,
    required this.onAdd,
    required this.onEdit,
    required this.onRemove,
  });

  final String title;
  final String description;
  final List<String> options;
  final VoidCallback onAdd;
  final ValueChanged<String> onEdit;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: screenHeight * 0.016),
      padding: EdgeInsets.all(screenWidth * 0.04),
      decoration: BoxDecoration(
        color: ColorConstants.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ColorConstants.primaryBtnLightColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: ColorConstants.black,
                        fontFamily: FontConstant.archivoBold,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.004),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: ColorConstants.grey888,
                        fontFamily: FontConstant.archivoRegular,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onAdd,
                icon: const Icon(Icons.add_circle_outline_rounded),
                color: ColorConstants.primaryBtnColor,
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.012),
          if (options.isEmpty)
            Text(
              'No options added yet.',
              style: TextStyle(
                fontSize: 13,
                color: ColorConstants.grey888,
                fontFamily: FontConstant.archivoRegular,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options.map((String option) {
                return InputChip(
                  label: Text(option),
                  onPressed: () => onEdit(option),
                  onDeleted: () => onRemove(option),
                  deleteIconColor: ColorConstants.grey888,
                  backgroundColor: ColorConstants.primaryBtnLightColor,
                  side: BorderSide.none,
                  labelStyle: TextStyle(
                    color: ColorConstants.black,
                    fontFamily: FontConstant.archivoRegular,
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
