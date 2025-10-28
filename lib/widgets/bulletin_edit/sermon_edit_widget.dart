import 'package:flutter/material.dart';
import 'package:worship_app_v2/utilities/formatting.dart';
import '../../services/bulletin_form_controller.dart';

/// A composite component that handles sermon information input.
/// This component now directly integrates form field logic, removing dependency on BulletinTextFormField.
class SermonEditWidget extends StatelessWidget {
  /// The title for this section
  final String title;

  /// Optional description for the section
  final String? description;

  const SermonEditWidget({
    super.key,
    this.title = 'SERMON',
    this.description = 'Information about the sermon message',
  });

  @override
  Widget build(BuildContext context) {
    final formController = BulletinFormController(); // Instantiate the form controller

    return Column(
      children: [
        FM.BuildHeading2(title),

        // Sermon Title (required)
        TextFormField(
          controller: formController.getController(BulletinFormFields.sermon),
          decoration: InputDecoration(
            labelText: 'Sermon Title',
            hintText: 'Enter the sermon title...',
            errorText: formController.getValidationError(BulletinFormFields.sermon),
            border: const OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.words,
          onChanged: (value) {
            formController.updateField(BulletinFormFields.sermon, value);
          },
          validator: (value) {
            return formController.validateAll() ? null : 'This field is required';
          },
        ),

        const SizedBox(height: 16),

        // Presenter and Author in a row
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: formController.getController(BulletinFormFields.sermonPresenter),
                decoration: InputDecoration(
                  labelText: 'Sermon Presenter',
                  hintText: 'Who is presenting the sermon?',
                  errorText: formController.getValidationError(BulletinFormFields.sermonPresenter),
                  border: const OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                onChanged: (value) {
                  formController.updateField(BulletinFormFields.sermonPresenter, value);
                },
                validator: (value) {
                  return formController.validateAll() ? null : 'This field is required';
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: formController.getController(BulletinFormFields.sermonAuthor),
                decoration: InputDecoration(
                  labelText: 'Sermon Author',
                  hintText: 'Who wrote the sermon?',
                  errorText: formController.getValidationError(BulletinFormFields.sermonAuthor),
                  border: const OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                onChanged: (value) {
                  formController.updateField(BulletinFormFields.sermonAuthor, value);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}