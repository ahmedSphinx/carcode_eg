import 'package:carcode_eg/services/logging_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../l10n/app_localizations.dart';
import '../../models/vin_data_model.dart';
import '../../services/pdf_service.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/history/history_bloc.dart';
import '../../blocs/history/history_event.dart';
import '../../blocs/history/history_state.dart';

class VinResultsScreen extends StatefulWidget {
  final VinDataModel? data;

  const VinResultsScreen({super.key, this.data});

  @override
  State<VinResultsScreen> createState() => _VinResultsScreenState();
}

class _VinResultsScreenState extends State<VinResultsScreen> {
  bool _isSaved = false;

  @override
  void initState() {
    super.initState();
    // Check if already saved by looking at history state
    final historyState = context.read<HistoryBloc>().state;
    if (historyState is HistoryLoaded && widget.data != null) {
      _isSaved = historyState.items.any((item) => item.vin == widget.data!.vin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = widget.data;
    if (data == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.results)),
        body: const Center(child: Text('No data provided')),
      );
    }
    AppLogging.inspec(data);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.vinDetails),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'save':
                  if (!_isSaved) _saveVinData(context);
                  break;
                case 'share':
                  _shareVinData(context);
                  break;
                case 'pdf':
                  _generatePdf(context);
                  break;
                case 'close':
                  Navigator.of(context).pop();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'close',
                child: ListTile(
                  title: Text(l10n.cancel),
                  trailing: const Icon(Icons.close),
                ),
              ),
              PopupMenuItem(
                value: 'save',
                child: ListTile(
                  title: Text(_isSaved ? l10n.saved : l10n.saveToHistory),
                  trailing: Icon(
                    _isSaved ? Icons.bookmark : Icons.bookmark_border,
                  ),
                ),
              ),
              PopupMenuItem(
                value: 'share',
                child: ListTile(
                  title: Text(l10n.share),
                  trailing: const Icon(Icons.share),
                ),
              ),
              PopupMenuItem(
                value: 'pdf',
                child: ListTile(
                  title: Text(l10n.generatePdf),
                  trailing: const Icon(Icons.picture_as_pdf),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero VIN Display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.directions_car,
                    size: 48,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'VIN',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    data.vin,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontFamily: 'monospace',
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (data.imageUrl != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      height: 120,
                      width: 160,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: NetworkImage(data.imageUrl!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Vehicle Overview Section
            _buildSection(
              context: context,
              icon: Icons.info,
              title: l10n.vehicleInfo,
              color: Colors.blue,
              children: [
                if (data.make != null) _buildInfoChip('Make', data.make!),
                if (data.model != null) _buildInfoChip('Model', data.model!),
                if (data.modelYear != null) _buildInfoChip('Year', data.modelYear!),
                if (data.vehicleType != null) _buildInfoChip('Type', data.vehicleType!),
                if (data.bodyClass != null) _buildInfoChip('Body Class', data.bodyClass!),
              ],
            ),

            // Engine & Performance Section
            _buildSection(
              context: context,
              icon: Icons.engineering,
              title: 'Engine & Performance',
              color: Colors.orange,
              children: [
                if (data.engineModel != null) _buildInfoChip('Engine Model', data.engineModel!),
                if (data.engineCylinders != null) _buildInfoChip('Cylinders', data.engineCylinders!),
                if (data.engineDisplacement != null) _buildInfoChip('Displacement', '${data.engineDisplacement}L'),
                if (data.fuelTypePrimary != null) _buildInfoChip('Fuel Type', data.fuelTypePrimary!),
                if (data.raw['Engine Brake (hp) From'] != null) _buildInfoChip('Horsepower', '${data.raw['Engine Brake (hp) From']} HP'),
                if (data.raw['Turbo'] == 'Yes') _buildInfoChip('Turbo', 'Yes'),
                if (data.raw['Top Speed (MPH)'] != null) _buildInfoChip('Top Speed', '${data.raw['Top Speed (MPH)']} MPH'),
                if (data.raw['Transmission Style'] != null) _buildInfoChip('Transmission', data.raw['Transmission Style']),
                if (data.raw['Transmission Speeds'] != null) _buildInfoChip('Speeds', data.raw['Transmission Speeds']),
                if (data.raw['Drive Type'] != null) _buildInfoChip('Drive Type', data.raw['Drive Type']),
              ],
            ),

            // Safety Features Section
            _buildSection(
              context: context,
              icon: Icons.security,
              title: 'Safety Features',
              color: Colors.green,
              children: [
                if (data.raw['Anti-lock Braking System (ABS)'] == 'Standard') _buildInfoChip('ABS', 'Standard'),
                if (data.raw['Electronic Stability Control (ESC)'] == 'Standard') _buildInfoChip('ESC', 'Standard'),
                if (data.raw['Traction Control'] == 'Standard') _buildInfoChip('Traction Control', 'Standard'),
                if (data.raw['Front Air Bag Locations'] != null) _buildInfoChip('Front Airbags', 'Yes'),
                if (data.raw['Side Air Bag Locations'] != null) _buildInfoChip('Side Airbags', 'Yes'),
                if (data.raw['Curtain Air Bag Locations'] != null) _buildInfoChip('Curtain Airbags', 'Yes'),
                if (data.raw['Forward Collision Warning (FCW)'] == 'Standard') _buildInfoChip('Forward Collision Warning', 'Yes'),
                if (data.raw['Crash Imminent Braking (CIB)'] == 'Standard') _buildInfoChip('Automatic Emergency Braking', 'Yes'),
                if (data.raw['Blind Spot Warning (BSW)'] == 'Standard') _buildInfoChip('Blind Spot Warning', 'Yes'),
                if (data.raw['Backup Camera'] == 'Standard') _buildInfoChip('Backup Camera', 'Yes'),
                if (data.raw['Daytime Running Light (DRL)'] == 'Standard') _buildInfoChip('Daytime Running Lights', 'Yes'),
              ],
            ),

            // Dimensions & Specifications Section
            _buildSection(
              context: context,
              icon: Icons.straighten,
              title: 'Dimensions & Specifications',
              color: Colors.purple,
              children: [
                if (data.raw['Number of Doors'] != null) _buildInfoChip('Doors', data.raw['Number of Doors']),
                if (data.raw['Number of Seats'] != null) _buildInfoChip('Seats', data.raw['Number of Seats']),
                if (data.raw['Number of Seat Rows'] != null) _buildInfoChip('Seat Rows', data.raw['Number of Seat Rows']),
                if (data.raw['Wheel Base (inches) From'] != null) _buildInfoChip('Wheelbase', '${data.raw['Wheel Base (inches) From']}"'),
                if (data.raw['Wheel Size Front (inches)'] != null) _buildInfoChip('Wheel Size', '${data.raw['Wheel Size Front (inches)']}"'),
                if (data.raw['Gross Vehicle Weight Rating From'] != null) _buildInfoChip('GVWR', data.raw['Gross Vehicle Weight Rating From']),
                if (data.raw['Axles'] != null) _buildInfoChip('Axles', data.raw['Axles']),
                if (data.raw['Number of Wheels'] != null) _buildInfoChip('Wheels', data.raw['Number of Wheels']),
              ],
            ),

            // Manufacturing Section
            _buildSection(
              context: context,
              icon: Icons.factory,
              title: 'Manufacturing',
              color: Colors.brown,
              children: [
                if (data.raw['Manufacturer Name'] != null) _buildInfoChip('Manufacturer', data.raw['Manufacturer Name']),
                if (data.plantCountry != null) _buildInfoChip('Plant Country', data.plantCountry!),
                if (data.plantCity != null) _buildInfoChip('Plant City', data.plantCity!),
                if (data.raw['Engine Manufacturer'] != null) _buildInfoChip('Engine Manufacturer', data.raw['Engine Manufacturer']),
              ],
            ),

            // Additional Features Section
            _buildSection(
              context: context,
              icon: Icons.star,
              title: 'Additional Features',
              color: Colors.teal,
              children: [
                if (data.raw['Keyless Ignition'] == 'Standard') _buildInfoChip('Keyless Ignition', 'Yes'),
                if (data.raw['Tire Pressure Monitoring System (TPMS) Type'] != null) _buildInfoChip('TPMS', data.raw['Tire Pressure Monitoring System (TPMS) Type']),
                if (data.raw['Auto-Reverse System for Windows and Sunroofs'] == 'Standard') _buildInfoChip('Auto-Reverse Windows', 'Yes'),
                if (data.raw['Semiautomatic Headlamp Beam Switching'] == 'Standard') _buildInfoChip('Auto Headlights', 'Yes'),
                if (data.raw['Seat Belt Type'] != null) _buildInfoChip('Seat Belts', data.raw['Seat Belt Type']),
                if (data.raw['Steering Location'] != null) _buildInfoChip('Steering', data.raw['Steering Location']),
              ],
            ),

            // Raw Data Section (Collapsible)
            ExpansionTile(
              title: Text(
                'Technical Details',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              leading: Icon(
                Icons.code,
                color: Theme.of(context).colorScheme.primary,
              ),
              children: [
                Container(
                  padding: const EdgeInsets.all(16.0),
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: data.raw.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4.0),
                        child: Text(
                          '${entry.key}: ${entry.value}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 80), // Space for bottom navigation
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color color,
    required List<Widget> children,
  }) {
    if (children.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _saveVinData(BuildContext context) async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated || authState.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول لحفظ النتائج')),
      );
      return;
    }

    try {
      context.read<HistoryBloc>().add(
        HistoryItemSaved(uid: authState.user!.uid, vinData: widget.data!),
      );

      setState(() {
        _isSaved = true;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ النتيجة في السجل')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('فشل في الحفظ: $e')));
    }
  }

  void _shareVinData(BuildContext context) {
    final data = widget.data;
    if (data == null) return;

    final shareText =
        '''
VIN: ${data.vin}

${data.make != null ? 'Make: ${data.make}\n' : ''}${data.model != null ? 'Model: ${data.model}\n' : ''}${data.modelYear != null ? 'Year: ${data.modelYear}\n' : ''}${data.vehicleType != null ? 'Type: ${data.vehicleType}\n' : ''}

${data.engineModel != null ? 'Engine: ${data.engineModel}\n' : ''}${data.engineCylinders != null ? 'Cylinders: ${data.engineCylinders}\n' : ''}${data.engineDisplacement != null ? 'Displacement: ${data.engineDisplacement}\n' : ''}${data.fuelTypePrimary != null ? 'Fuel: ${data.fuelTypePrimary}\n' : ''}

Generated by CarCode EG
'''
            .trim();

    Share.share(shareText, subject: 'VIN Decode Results - ${data.vin}');
  }

  Future<void> _generatePdf(BuildContext context) async {
    final data = widget.data;
    if (data == null) return;

    try {
      final pdfService = PdfService();
      final pdfFile = await pdfService.generateVinReport(data);
      await pdfService.sharePdf(pdfFile);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate PDF: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}
