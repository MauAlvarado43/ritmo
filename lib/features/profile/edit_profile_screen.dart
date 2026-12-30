import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/labeled_field.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/segmented_control.dart';
import '../../ui/widgets/sheets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final name = TextEditingController(text: store.user['name']),
      phone = TextEditingController(text: store.user['phone']),
      goal = TextEditingController(text: store.user['goal']),
      bio = TextEditingController(text: store.user['bio']);
  late String? sex = store.user['sex'];
  late DateTime? born = store.user['birth_date'] == null
      ? null
      : parseDay(store.user['birth_date']);
  late num? height = store.user['height_cm'];
  @override
  Widget build(BuildContext context) => Screen(
    title: 'Tus datos',
    bottom: AppButton('Guardar datos', Icons.save_outlined, () async {
      if (name.text.trim().isEmpty) return toast(context, 'Escribe tu nombre.', bad: true);
      await store.saveProfile({
        'name': name.text.trim(),
        'goal': goal.text.trim(),
        'sex': sex,
        'birth_date': born == null ? null : iso(born!),
        'height_cm': height,
        if (!Config.local) 'phone': phone.text.trim(),
        if (store.isCoach) 'bio': bio.text.trim(),
      });
      if (context.mounted) Navigator.pop(context);
    }),
    children: [
      LabeledField(
        'Nombre',
        child: TextField(controller: name, textCapitalization: TextCapitalization.words),
      ),
      if (!Config.local)
        LabeledField(
          'Teléfono',
          child: TextField(controller: phone, keyboardType: TextInputType.phone),
        ),
      if (store.isCoach)
        LabeledField(
          'Sobre ti',
          hint: 'Lo leen los miembros cuando buscan coach.',
          child: TextField(controller: bio, maxLines: 3, maxLength: 600),
        ),
      LabeledField(
        'Qué buscas',
        child: TextField(
          controller: goal,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Ganar músculo, bajar grasa, fuerza'),
        ),
      ),
      LabeledField(
        'Cuerpo',
        child: SegmentedControl<String?>(
          value: sex,
          options: const [('f', 'Mujer'), ('m', 'Hombre')],
          onChanged: (v) => setState(() => sex = v),
        ),
      ),
      DetailRow(
        'Fecha de nacimiento',
        born == null ? 'Elegir' : longDateYear(born!),
        onTap: () async {
          final d = await showDatePicker(
            context: context,
            initialDate: born ?? DateTime(1998),
            firstDate: DateTime(1920),
            lastDate: addDays(today, -365 * 12),
          );
          if (d != null) setState(() => born = d);
        },
      ),
      DetailRow(
        'Estatura',
        height == null ? 'Escribir' : '${trim(height)} cm',
        onTap: () async {
          final v = await askNumber(context, 'estatura', height ?? 170, unit: 'cm');
          if (v != null && v >= 80 && v <= 250) setState(() => height = v);
        },
      ),
    ],
  );
}
