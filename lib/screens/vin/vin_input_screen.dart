// VIN Input Screen - Main screen for entering or scanning VINs.
// Features: TextField with live validation, camera scanner button, voice input,
// recent VINs quick access, and decode button with BLoC integration.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';

import '../../l10n/app_localizations.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/history/history_bloc.dart';
import '../../blocs/history/history_event.dart';
import '../../blocs/vin/vin_bloc.dart';
import '../../services/logging_service.dart';

class VinInputScreen extends StatefulWidget {
   const VinInputScreen({super.key, });

  @override
  State<VinInputScreen> createState() => _VinInputScreenState();
}

class _VinInputScreenState extends State<VinInputScreen> {
  final _vinController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isValidating = false;
  final ImagePicker _imagePicker = ImagePicker();
  final TextRecognizer _textRecognizer = TextRecognizer();
  bool _isProcessingImage = false;

  @override
  void dispose() {
    _vinController.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  void _decodeVin() {
    if (_formKey.currentState!.validate()) {
      final vin = _vinController.text.trim().toUpperCase();
      context.read<VinBloc>().add(VinDecodeRequested(vin));
    }
  }

  Future<void> _scanVin() async {
    if (_isProcessingImage) return;

    final l10n = AppLocalizations.of(context)!;

    try {
      // Show options dialog
      final source = await showDialog<ImageSource>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.scanNow),
          content: const Text('Choose image source'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(ImageSource.camera),
              child: const Text('Camera'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(ImageSource.gallery),
              child: const Text('Gallery'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      );

      if (source == null) return;

      setState(() => _isProcessingImage = true);

      // Pick image
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile == null) {
        setState(() => _isProcessingImage = false);
        return;
      }

      // Crop the image (optional - skip if cropping fails)
      CroppedFile? croppedFile;
      try {
        croppedFile = await ImageCropper().cropImage(
          sourcePath: pickedFile.path,
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Crop Image',
              toolbarColor: Theme.of(context).colorScheme.primary,
              toolbarWidgetColor: Colors.white,
              lockAspectRatio: false,
            ),
            IOSUiSettings(
              title: 'Crop Image',
            ),
          ],
        );
      } catch (cropError) {
        AppLogging.logWarning('Image cropping failed, proceeding with original image: $cropError');
        // If cropping fails, use the original image
        croppedFile = null;
      }

      // Use cropped image if available, otherwise use original
      final imagePath = croppedFile?.path ?? pickedFile.path;

      // Process image with OCR
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      // Extract VIN from recognized text
      final vin = _extractVinFromText(recognizedText.text);

      if (vin != null) {
        _vinController.text = vin;
        setState(() {});

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('VIN detected: $vin'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            duration: const Duration(seconds: 3),
          ),
        );

        AppLogging.logInfo('VIN scanned successfully: $vin');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('No VIN detected in image'),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 3),
          ),
        );

        AppLogging.logWarning('No VIN detected in scanned image');
      }
    } catch (e) {
      AppLogging.logError('Error scanning VIN: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Error scanning image'),
          backgroundColor: Theme.of(context).colorScheme.error,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() => _isProcessingImage = false);
    }
  }

  String? _extractVinFromText(String text) {
    // Clean the text
    final cleanText = text.replaceAll(RegExp(r'[^A-HJ-NPR-Z0-9]'), '').toUpperCase();

    // Look for 17-character sequences that match VIN format
    for (int i = 0; i <= cleanText.length - 17; i++) {
      final potentialVin = cleanText.substring(i, i + 17);

      // Basic VIN validation
      if (_isValidVinFormat(potentialVin)) {
        return potentialVin;
      }
    }

    // If no exact 17-char match, look for patterns in original text
    final lines = text.split('\n');
    for (final line in lines) {
      final words = line.split(RegExp(r'\s+'));
      for (final word in words) {
        final cleanWord = word.replaceAll(RegExp(r'[^A-HJ-NPR-Z0-9]'), '').toUpperCase();
        if (cleanWord.length == 17 && _isValidVinFormat(cleanWord)) {
          return cleanWord;
        }
      }
    }

    return null;
  }

  bool _isValidVinFormat(String vin) {
    if (vin.length != 17) return false;

    // Check for invalid characters (I, O, Q)
    if (vin.contains(RegExp(r'[IOQ]'))) return false;

    // Check alphanumeric
    if (!RegExp(r'^[A-HJ-NPR-Z0-9]{17}$').hasMatch(vin)) return false;

    return true;
  }

  void _useVoiceInput() {
    // TODO: Implement voice input
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.voiceComingSoon),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pasteFromClipboard() async {
    final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
    String? pastedText = clipboardData?.text;

    if (pastedText != null) {
      // Use the pastedText, for example, set it to a TextEditingController
      // _textEditingController.text = pastedText;
      _vinController.text = pastedText;
      setState(() {});

      AppLogging.logInfo('Pasted text: $pastedText');
    } else {
      AppLogging.logInfo('Clipboard is empty or contains non-text data.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.enterVin),
        centerTitle: true,
      ),
      body: BlocConsumer<VinBloc, VinState>(
        listener: (context, state) {
          if (state is VinSuccess) {
            // Save to history
            final authState = context.read<AuthBloc>().state;
            if (authState is AuthAuthenticated && authState.user != null) {
              context.read<HistoryBloc>().add(HistoryItemSaved(uid: authState.user!.uid, vinData: state.data));
            }
      
            // Navigate to results screen
            context.push('/results', extra: state.data);
          } else if (state is VinFailure) {
            // Show error
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.failure.message),
                backgroundColor: theme.colorScheme.error,
                action: SnackBarAction(
                  label: l10n.retry,
                  textColor: Colors.white,
                  onPressed: _decodeVin,
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is VinLoading;
          
      
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Image/Icon
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          theme.colorScheme.primary.withValues(alpha: 0.1),
                          theme.colorScheme.secondary.withValues(alpha: 0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.directions_car,
                        size: 100,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
      
                  const SizedBox(height: 32),
      
                  // Title
                  Text(
                    l10n.decode,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
      
                  const SizedBox(height: 8),
      
                  // Subtitle
                  Text(
                    l10n.hintVin,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.7,
                      ),
                    ),
                    textAlign: TextAlign.center,
                  ),
      
                  const SizedBox(height: 32),
      
                  // VIN Input Field
                  TextFormField(
                    controller: _vinController,
                    maxLength: 17,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: l10n.vin,
                      hintText: '1HGBH41JXMN109186',
                      prefixIcon: const Icon(Icons.pin_outlined),
                      suffixIcon: _vinController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _vinController.clear();
                                setState(() {});
                              },
                            )
                          : IconButton(
                              icon: const Icon(Icons.paste_outlined),
                              onPressed: _pasteFromClipboard,
                            ),
                      helperText: 'Example: 1HGBH41JXMN109186',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.pleaseEnterVin;
                      }
      
                      final vin = value.trim().toUpperCase();
                      if (vin.length != 17) {
                        return l10n.vinMustBe17Chars;
                      }
      
                      // Basic format check (no I, O, Q)
                      if (vin.contains(RegExp(r'[IOQ]'))) {
                        return l10n.vinCannotContainIOQ;
                      }
      
                      // Alphanumeric check
                      if (!RegExp(r'^[A-HJ-NPR-Z0-9]{17}$').hasMatch(vin)) {
                        return l10n.invalidVinFormat;
                      }
      
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        _isValidating = value.length == 17;
                      });
      
                      // Auto-validate when 17 characters
                      if (value.length == 17) {
                        _formKey.currentState?.validate();
                      }
                    },
                  ),
      
                  const SizedBox(height: 24),
      
                  // Action Buttons Row
                  Row(
                    children: [
                      // Scanner Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isLoading ? null : _scanVin,
                          icon: const Icon(Icons.qr_code_scanner),
                          label: Text(l10n.scanNow),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
      
                      const SizedBox(width: 12),
      
                      // Voice Input Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isLoading ? null : _useVoiceInput,
                          icon: const Icon(Icons.mic_outlined),
                          label: Text(l10n.voice),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
      
                  const SizedBox(height: 16),
      
                  // Decode Button
                  SizedBox(
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: isLoading ? null : _decodeVin,
                      icon: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.search),
                      label: Text(
                        isLoading ? l10n.decoding : l10n.decode,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
      
                  const SizedBox(height: 32),
      
                  // Info Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: theme.colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.tips,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildTip(context, '• ${l10n.vinStructure}'),
                          _buildTip(context, '• ${l10n.vinExcludes}'),
                          _buildTip(context, '• ${l10n.vinLocation}'),
                          _buildTip(context, '• ${l10n.useScanner}'),
                        ],
                      ),
                    ),
                  ),
      
                  const SizedBox(height: 24),
      
                  // Recent VINs (placeholder)
                  if (state is VinInitial) ...[
                    Text(
                      l10n.recentSearches,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildRecentVinPlaceholder(context),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTip(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
        ),
      ),
    );
  }

  Widget _buildRecentVinPlaceholder(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Text(
            l10n.noRecentSearches,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}
