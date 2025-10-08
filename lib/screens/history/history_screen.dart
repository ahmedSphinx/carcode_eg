

import 'dart:developer';

import 'package:carcode_eg/services/logging_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/history/history_bloc.dart';
import '../../blocs/history/history_event.dart';
import '../../blocs/history/history_state.dart';
import '../../l10n/app_localizations.dart';
import '../../models/history_item_model.dart';
import '../../services/pdf_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = context.watch<AuthBloc>().state;

    if (authState is! AuthAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.history)),
        body: const Center(child: Text('Please login to view history')),
      );
    }

    final uid = authState.user!.uid;

    return BlocConsumer<HistoryBloc, HistoryState>(
      listener: (context, state) {
        if (state is HistoryDeleted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Deleted ${state.vin}')));
        } else if (state is HistoryError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        } else if (state is HistorySynced) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Synced ${state.syncedCount} items')),
          );
        }
      },
      builder: (context, state) {
        

        if (state is HistoryInitial) {
          context.read<HistoryBloc>().add(HistoryLoadRequested(uid: uid));
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.history),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search VIN...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                  onChanged: (query) {
                    context.read<HistoryBloc>().add(
                      HistorySearchChanged(query),
                    );
                  },
                ),
              ),
            ),
            actions: [
              if (state is HistoryLoaded && state.isOffline)
                IconButton(
                  icon: const Icon(Icons.sync),
                  onPressed: () {
                    context.read<HistoryBloc>().add(HistorySyncRequested(uid));
                  },
                  tooltip: 'Sync offline data',
                ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'clear') {
                    _showClearDialog(context, uid);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'clear',
                    child: Text('Clear All History'),
                  ),
                ],
              ),
            ],
          ),
          body: _buildBody(context, state, uid),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, HistoryState state, String uid) {
    if (state is HistoryInitial || state is HistoryLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is HistoryError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(state.message),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<HistoryBloc>().add(HistoryLoadRequested(uid: uid));
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state is HistoryEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No history yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Decoded VINs will appear here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    if (state is HistoryLoaded) {
      return RefreshIndicator(
        onRefresh: () async {
          context.read<HistoryBloc>().add(HistoryRefreshed(uid));
        },
        child: Column(
          children: [
            if (state.isOffline)
              Container(
                width: double.infinity,
                color: Theme.of(context).colorScheme.secondaryContainer,
                padding: const EdgeInsets.all(8),
                child: Text(
                  'Offline mode - Showing cached data',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: state.items.length,
                itemBuilder: (context, index) {
                  final item = state.items[index];
                  return _buildHistoryItem(context, item, uid);
                },
              ),
            ),
          ],
        ),
      );
    }

    if (state is HistorySyncing) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Syncing offline data...'),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildHistoryItem(
    BuildContext context,
    HistoryItemModel item,
    String uid,
  ) {


    // AppLogging.logInfo(item);
    final dateFormat = DateFormat('MMM d, yyyy HH:mm');
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ExpansionTile(
        title: Text(
          item.vin,
          style: theme.textTheme.titleMedium?.copyWith(
            fontFamily: 'monospace',
            letterSpacing: 1,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${item.decodedData.make ?? 'Unknown'} ${item.decodedData.model ?? ''} ${item.decodedData.modelYear ?? ''}'
                  .trim(),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 2),
            Text(
              dateFormat.format(item.timestamp),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.pdfGenerated)
              Icon(
                Icons.picture_as_pdf,
                color: theme.colorScheme.primary,
                size: 20,
              ),
            PopupMenuButton<String>(
              onSelected: (value) =>
                  _handleMenuAction(context, value, item, uid),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility),
                      SizedBox(width: 8),
                      Text('View Details'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'pdf',
                  child: Row(
                    children: [
                      Icon(Icons.picture_as_pdf),
                      SizedBox(width: 8),
                      Text('Generate PDF'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Vehicle Info
                _buildExpandedSection('Vehicle Information', [
                  _buildInfoRow(
                    'Make',
                    item.decodedData.make ?? 'Not available',
                  ),
                  _buildInfoRow(
                    'Model',
                    item.decodedData.model ?? 'Not available',
                  ),
                  _buildInfoRow(
                    'Year',
                    item.decodedData.modelYear ?? 'Not available',
                  ),
                  _buildInfoRow(
                    'Type',
                    item.decodedData.vehicleType ?? 'Not available',
                  ),
                ]),

                // Engine Info
                _buildExpandedSection('Engine', [
                  _buildInfoRow(
                    'Model',
                    item.decodedData.engineModel ?? 'Not available',
                  ),
                  _buildInfoRow(
                    'Cylinders',
                    item.decodedData.engineCylinders ?? 'Not available',
                  ),
                  _buildInfoRow(
                    'Displacement',
                    item.decodedData.engineDisplacement ?? 'Not available',
                  ),
                  _buildInfoRow(
                    'Fuel Type',
                    item.decodedData.fuelTypePrimary ?? 'Not available',
                  ),
                ]),

                // Body Info
                _buildExpandedSection('Body', [
                  _buildInfoRow(
                    'Class',
                    item.decodedData.bodyClass ?? 'Not available',
                  ),
                ]),

                // Plant Info
                _buildExpandedSection('Manufacturing Plant', [
                  _buildInfoRow(
                    'Country',
                    item.decodedData.plantCountry ?? 'Not available',
                  ),
                  _buildInfoRow(
                    'City',
                    item.decodedData.plantCity ?? 'Not available',
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedSection(String title, List<Widget> children) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        ...children,
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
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

  void _handleMenuAction(
    BuildContext context,
    String action,
    HistoryItemModel item,
    String uid,
  ) {
    switch (action) {
      case 'view':
        context.go('/results', extra: item.decodedData);
        break;
      case 'pdf':
        _generatePdf(context, item.decodedData);
        break;
      case 'delete':
        _showDeleteDialog(context, item, uid);
        break;
    }
  }

  void _showDeleteDialog(
    BuildContext context,
    HistoryItemModel item,
    String uid,
  ) {
    final bloc = context.read<HistoryBloc>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete History Item'),
        content: Text(
          'Are you sure you want to delete the history for VIN ${item.vin}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              bloc.add(HistoryItemDeleted(uid: uid, vin: item.vin));
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context, String uid) {
    final bloc = context.read<HistoryBloc>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All History'),
        content: const Text(
          'Are you sure you want to delete all history items? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              bloc.add(HistoryCleared(uid));
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  Future<void> _generatePdf(BuildContext context, dynamic data) async {
    try {
      final pdfService = PdfService();
      final pdfFile = await pdfService.generateVinReport(data);
      await pdfService.sharePdf(pdfFile);

      // Update PDF status
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        context.read<HistoryBloc>().add(
          HistoryPdfStatusUpdated(
            uid: authState.user!.uid,
            vin: data.vin,
            generated: true,
          ),
        );
      }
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
