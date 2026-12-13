import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../experiments/experiment.dart';
import '../updates/release_update_service.dart';
import 'storage_test.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final _updateService = ReleaseUpdateService();
  final _package = PackageInfo.fromPlatform();
  UpdateCheckResult? _updateResult;

  static const _sections = <_Section>[
    _Section('Experiments', Icons.science_outlined),
    _Section('Transactions', Icons.receipt_long_outlined),
    _Section('Merchant Dashboard', Icons.storefront_outlined),
    _Section('Developer Logs', Icons.terminal_outlined),
    _Section('Settings', Icons.settings_outlined),
    _Section('About & Updates', Icons.info_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final wideLayout = MediaQuery.sizeOf(context).width >= 760;
    final body = _buildBody();
    return Scaffold(
      appBar: AppBar(
        title: Text(_sections[_selectedIndex].label),
        centerTitle: false,
      ),
      drawer: wideLayout ? null : Drawer(child: _navigationList()),
      body: wideLayout
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectSection,
                  labelType: NavigationRailLabelType.all,
                  destinations: _sections
                      .map(
                        (section) => NavigationRailDestination(
                          icon: Icon(section.icon),
                          label: Text(section.label),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            )
          : body,
    );
  }

  Widget _navigationList() => ListView(
        children: [
          const DrawerHeader(
            child: Text('UPI Payment Lab', style: TextStyle(fontSize: 24)),
          ),
          for (var i = 0; i < _sections.length; i++)
            ListTile(
              selected: i == _selectedIndex,
              leading: Icon(_sections[i].icon),
              title: Text(_sections[i].label),
              onTap: () {
                Navigator.pop(context);
                _selectSection(i);
              },
            ),
        ],
      );

  void _selectSection(int index) => setState(() => _selectedIndex = index);

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _experiments();
      case 1:
        return _emptyState(
          Icons.receipt_long_outlined,
          'No transactions yet',
          'Experiments will create records here in later phases.',
        );
      case 2:
        return _emptyState(
          Icons.storefront_outlined,
          'Merchant dashboard is planned',
          'Manual merchant verification begins in Phase 4.',
        );
      case 3:
        return _logs();
      case 4:
        return _settings();
      default:
        return _about();
    }
  }

  Widget _version() => FutureBuilder<PackageInfo>(
        future: _package,
        builder: (context, snapshot) {
          final info = snapshot.data;
          if (info == null) {
            return Text(
                snapshot.hasError ? 'Version unavailable' : 'Loading version…');
          }
          return Text('Version ${info.version} (build ${info.buildNumber})');
        },
      );

  Widget _experiments() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xff004d43),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              textColor: Colors.white,
              iconColor: Colors.white,
              leading: const Icon(Icons.save_outlined),
              title: const Text('Local storage test',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: _version(),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showDialog<void>(
                context: context,
                builder: (_) => const StorageTest(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _SafetyBanner(),
          const SizedBox(height: 20),
          Text(
            'Payment experiments',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text(
            'Each lab is independent. No real payment integration is included.',
          ),
          const SizedBox(height: 16),
          ...experiments.map(
            (experiment) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ListTile(
                  leading:
                      const CircleAvatar(child: Icon(Icons.science_outlined)),
                  title: Text(experiment.title),
                  subtitle: Text(
                    'Phase ${experiment.phase} · ${experiment.summary}',
                  ),
                  trailing: const Chip(label: Text('Coming soon')),
                  onTap: () => _showExperiment(experiment),
                ),
              ),
            ),
          ),
        ],
      );

  Widget _logs() => ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _SafetyBanner(),
          SizedBox(height: 16),
          Text('Developer logs', style: TextStyle(fontSize: 24)),
          SizedBox(height: 8),
          Text(
            'Structured, redacted logging will be added with the first interactive experiment. No payment data has been recorded.',
          ),
        ],
      );

  Widget _settings() => ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text('Settings', style: TextStyle(fontSize: 24)),
          SizedBox(height: 12),
          Card(
            child: ListTile(
              title: Text('Experiment mode'),
              subtitle: Text('Simulation/sandbox only by default'),
              trailing: Icon(Icons.lock_outline),
            ),
          ),
          SizedBox(height: 12),
          Card(
            child: ListTile(
              title: Text('Release source'),
              subtitle: Text(
                'Configure a public GitHub Releases endpoint before enabling checks',
              ),
            ),
          ),
        ],
      );

  Widget _about() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('UPI Payment Lab', style: TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          _version(),
          const SizedBox(height: 16),
          const Text(
            'Updates are checked only against a configured public release feed. APK downloads, SHA-256 verification, and the Android installer are deliberately separate adapters so private tokens never enter the app.',
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async =>
                setState(() => _updateResult = _updateService.check()),
            icon: const Icon(Icons.system_update_outlined),
            label: const Text('Check for updates'),
          ),
          if (_updateResult != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_updateResult!.message),
                ),
              ),
            ),
        ],
      );

  Widget _emptyState(IconData icon, String title, String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 64),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      );

  void _showExperiment(Experiment experiment) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                experiment.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(experiment.summary),
              const SizedBox(height: 16),
              const Text(
                'This experiment is intentionally unavailable until its roadmap phase is implemented.',
              ),
            ],
          ),
        ),
      );
}

class _Section {
  const _Section(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _SafetyBanner extends StatelessWidget {
  const _SafetyBanner();
  @override
  Widget build(BuildContext context) => Card(
        color: Theme.of(context).colorScheme.secondaryContainer,
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_outlined),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Learning environment: never enter a UPI PIN or banking password. Client-reported status is not independent payment verification.',
                ),
              ),
            ],
          ),
        ),
      );
}
