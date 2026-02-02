import 'package:finance_app/presentation/widgets/shared/custom_text_field.dart';
import 'package:finance_app/presentation/widgets/shared/form_section.dart';
import 'package:flutter/material.dart';

class DebtGeneralSection extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController personController;
  final Color cardColor;

  const DebtGeneralSection({
    super.key,
    required this.titleController,
    required this.personController,
    required this.cardColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormSection(
          title: '',
          children: [
            CustomTextField(
              controller: personController,
              label: 'Nama Orang',
              hint: 'Siapa nama orangnya?',
              icon: Icons.person_outline_rounded,
              fillColor: cardColor,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama orang wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: titleController,
              label: 'Judul / Keperluan',
              hint: 'Contoh: Pinjam uang makan',
              icon: Icons.edit_note_rounded,
              fillColor: cardColor,
            ),
          ],
        ),
      ],
    );
  }
}
