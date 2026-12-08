import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../common/ui.dart';
import '../../../models/e_provider_model.dart';
import '../../../repositories/upload_repository.dart';
import '../../../services/auth_service.dart';
import '../../../services/settings_service.dart';
import '../controllers/quotes_controller.dart';

/// "Ask for a quote": opened from the end of a provider's service list. Arguments: the EProvider.
class RequestQuoteView extends StatefulWidget {
  @override
  State<RequestQuoteView> createState() => _RequestQuoteViewState();
}

class _RequestQuoteViewState extends State<RequestQuoteView> {
  final QuotesController c = Get.find<QuotesController>();
  final _uploads = UploadRepository();
  final _description = TextEditingController();
  late final TextEditingController _phone;
  final List<File> _photos = [];
  final List<String> _uuids = [];
  String _timing = 'flexible';
  bool _uploading = false;
  bool _busy = false;
  late final EProvider provider;

  @override
  void initState() {
    super.initState();
    provider = Get.arguments as EProvider;
    _phone = TextEditingController(text: Get.find<AuthService>().user.value.phoneNumber ?? '');
  }

  @override
  void dispose() {
    _description.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    if (_photos.length >= 3 || _uploading) return;
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (picked == null) return;
      final file = File(picked.path);
      setState(() => _uploading = true);
      final uuid = await _uploads.image(file, 'image');
      setState(() {
        _photos.add(file);
        _uuids.add(uuid);
      });
    } catch (e) {
      Get.showSnackbar(Ui.ErrorSnackBar(message: e.toString().replaceFirst('Exception: ', '')));
    }
    if (mounted) setState(() => _uploading = false);
  }

  Future<void> _send() async {
    final text = _description.text.trim();
    if (text.length < 10) {
      Get.showSnackbar(Ui.ErrorSnackBar(message: "Please describe what you need in at least 10 characters.".tr));
      return;
    }
    final address = Get.find<SettingsService>().address.value;
    setState(() => _busy = true);
    final ok = await c.create({
      'e_provider_id': provider.id,
      'description': text,
      'timing': _timing,
      'phone': _phone.text.trim(),
      'address': address.toJson(),
      'image': _uuids,
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop(); // not Get.back(): it would close the confirmation snackbar instead of the page
  }

  Widget _timingChip(String value, String label) {
    final selected = _timing == value;
    final color = Get.theme.colorScheme.secondary;
    return ChoiceChip(
      label: Text(label.tr, style: TextStyle(color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w600)),
      selected: selected,
      showCheckmark: false,
      selectedColor: color,
      backgroundColor: Colors.white,
      side: BorderSide(color: color),
      onSelected: (_) => setState(() => _timing = value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final address = Get.find<SettingsService>().address.value;
    return Scaffold(
      appBar: AppBar(
        title: Text("Ask for a quote".tr, style: Get.textTheme.titleLarge),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back_ios, color: Get.theme.hintColor), onPressed: () => Get.back()),
      ),
      body: ListView(padding: EdgeInsets.all(16), children: [
        Text("Your request goes to ".tr + (provider.name ?? ''), style: Get.textTheme.titleSmall),
        SizedBox(height: 4),
        Text("Describe the job. The provider answers with a price. You only pay if you accept.".tr, style: Get.textTheme.bodySmall),
        SizedBox(height: 16),
        TextField(
          controller: _description,
          maxLines: 5,
          maxLength: 500,
          decoration: InputDecoration(
              labelText: "What do you need?".tr, hintText: "Describe the job, the size, anything useful...".tr, border: OutlineInputBorder()),
        ),
        SizedBox(height: 12),
        Text("When?".tr, style: Get.textTheme.titleSmall),
        SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          _timingChip('today', 'Today'),
          _timingChip('this_week', 'This week'),
          _timingChip('flexible', 'Flexible'),
        ]),
        SizedBox(height: 16),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(labelText: "Phone".tr, border: OutlineInputBorder()),
        ),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.all(12),
          decoration: Ui.getBoxDecoration(),
          child: Row(children: [
            Icon(Icons.place_outlined, color: Get.theme.focusColor),
            SizedBox(width: 8),
            Expanded(child: Text((address.address ?? '').isEmpty ? "No address selected".tr : address.address!, style: Get.textTheme.bodyMedium)),
          ]),
        ),
        SizedBox(height: 16),
        Text("Photos (optional, up to 3)".tr, style: Get.textTheme.titleSmall),
        SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ...List.generate(
              _photos.length,
              (i) => Stack(children: [
                    ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(_photos[i], width: 80, height: 80, fit: BoxFit.cover)),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _photos.removeAt(i);
                          _uuids.removeAt(i);
                        }),
                        child: Container(
                            decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                            child: Icon(Icons.close, color: Colors.white, size: 18)),
                      ),
                    ),
                  ])),
          if (_photos.length < 3)
            GestureDetector(
              onTap: _addPhoto,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(border: Border.all(color: Get.theme.focusColor), borderRadius: BorderRadius.circular(8)),
                child: _uploading ? Center(child: CircularProgressIndicator(strokeWidth: 2)) : Icon(Icons.add_a_photo_outlined, color: Get.theme.focusColor),
              ),
            ),
        ]),
        SizedBox(height: 24),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: (_busy || _uploading) ? null : _send,
            child: _busy ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)) : Text("Send request".tr),
          ),
        ),
        SizedBox(height: 8),
        Text("You can send up to 5 quote requests per week.".tr, textAlign: TextAlign.center, style: Get.textTheme.bodySmall),
      ]),
    );
  }
}
