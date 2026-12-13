import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'upi.dart';

class UpiPage extends StatefulWidget {
  const UpiPage({super.key, required this.onEvent});
  final ValueChanged<SessionEvent> onEvent;
  @override
  State<UpiPage> createState() => _UpiPageState();
}

class _UpiPageState extends State<UpiPage> {
  static const channel = MethodChannel('upi_lab/intent');
  static const labels = [
    'Receiver UPI ID (VPA)',
    'Receiver name',
    'Amount in INR',
    'Transaction reference',
    'Description (optional)',
    'Merchant category code (optional)'
  ];
  final form = GlobalKey<FormState>();
  final inputs = List.generate(6, (_) => TextEditingController());
  final scroll = ScrollController();
  final resultKey = GlobalKey();
  PaymentRequest? request;
  IntentReport? report;
  bool live = false, busy = false;
  Outcome scenario = Outcome.success;
  List<String> timeline = [];
  String? package;
  List<Map<String, String>> apps = [];

  @override
  void initState() {
    super.initState();
    inputs[3].text = newReference();
  }

  @override
  void dispose() {
    for (final c in inputs) {
      c.dispose();
    }
    scroll.dispose();
    super.dispose();
  }

  void _clear() {
    request = null;
    report = null;
    timeline = [];
    apps = [];
    package = null;
  }

  void _mode(bool real) {
    if (real == live) return;
    form.currentState?.reset();
    setState(() {
      live = real;
      _clear();
      for (final c in inputs) {
        c.clear();
      }
      inputs[3].text = newReference();
    });
  }

  void _sample() {
    form.currentState?.reset();
    setState(() {
      _clear();
      final sample = [
        'demo@invalid',
        'Sample Store',
        '1.00',
        newReference(),
        'Grocery test',
        ''
      ];
      for (var i = 0; i < inputs.length; i++) {
        inputs[i].text = sample[i];
      }
    });
  }

  void _buildRequest() {
    if (!form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _clear();
      request = PaymentRequest.parse(inputs.map((c) => c.text).toList());
      timeline = ['Request prepared'];
    });
    _top();
    if (live) _findApps();
  }

  void _top() {
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void _record(IntentReport value, List<String> steps) {
    if (!mounted) return;
    final stages = [
      'Request prepared',
      ...steps,
      '${value.outcome.label} · unverified'
    ];
    widget.onEvent(SessionEvent(!live, value.outcome, stages));
    setState(() {
      report = value;
      timeline = stages;
      busy = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = resultKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target,
            duration: const Duration(milliseconds: 250));
      }
    });
  }

  Future<void> _findApps() async {
    setState(() {
      busy = true;
      apps = [];
      package = null;
      report = null;
    });
    try {
      final found = await channel.invokeListMethod<dynamic>('apps');
      if (!mounted) return;
      final items = (found ?? [])
          .map((item) => Map<String, String>.from(item as Map))
          .toList();
      if (items.isNotEmpty) {
        setState(() {
          apps = items;
          busy = false;
          timeline = ['Request prepared', 'Compatible handlers found'];
        });
        return;
      }
    } on Exception {
      // Discovery failures must never trigger an implicit launch.
    }
    _record(
        const IntentReport(Outcome.unavailable,
            warning:
                'No compatible app detected. Install or enable a trusted UPI app, then refresh.'),
        ['App discovery failed']);
  }

  Future<void> _launch() async {
    if (!live || busy || package == null || request == null) return;
    final app = apps.singleWhere((a) => a['package'] == package);
    final pay = request!;
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
              scrollable: true,
              title: const Text('Review real payment'),
              content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('₹${pay.amount}',
                        style: Theme.of(context).textTheme.headlineMedium),
                    Text('${pay.name}\n${pay.vpa}\nRef ${pay.reference}'),
                    if (pay.note.isNotEmpty) Text(pay.note),
                    const Divider(),
                    Text('${app['label']}\n${app['package']}'),
                    const SizedBox(height: 12),
                    const Text(
                        'Real money can move. Use only a trusted app. Confirm the receiver and amount there. If you already tried this payment, check your bank first.'),
                  ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialog, false),
                    child: const Text('Cancel')),
                FilledButton(
                    onPressed: () => Navigator.pop(dialog, true),
                    child: const Text('Open payment app')),
              ],
            ));
    if (!mounted) return;
    if (confirmed != true) {
      _record(
          const IntentReport(Outcome.cancelled,
              warning: 'Cancelled before opening an app.'),
          ['Review cancelled']);
      return;
    }
    setState(() {
      busy = true;
      timeline = ['Request prepared', 'Launch confirmed'];
      report = null;
    });
    try {
      final response = await channel.invokeMapMethod<String, dynamic>('launch',
          {'uri': pay.uri, 'package': app['package'], 'confirmed': true});
      final code = response?['code'] as int?;
      final raw = response?['raw'] as String?;
      final value = code == null || raw == null
          ? IntentReport(Outcome.unknown,
              code: code,
              warning: 'No readable response. Check your bank before retrying.')
          : IntentReport.parse(pay, code, raw);
      _record(value, ['Launch confirmed', 'Android returned']);
    } on PlatformException catch (e) {
      _record(
          IntentReport(
              e.code == 'unavailable' ? Outcome.unavailable : Outcome.blocked,
              warning: e.code == 'duplicate'
                  ? 'Reference already reserved. Check your bank before creating a new request.'
                  : 'Could not open the selected app. Check its availability and your bank before retrying.'),
          ['Launch stopped']);
    } on Exception {
      _record(
          const IntentReport(Outcome.unknown,
              warning: 'No reliable result. Check your bank before retrying.'),
          ['Result unavailable']);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pay = request;
    return PopScope(
        canPop: !busy || package != null,
        child: Scaffold(
          appBar: AppBar(title: const Text('UPI Intent')),
          body: SafeArea(
              child: SingleChildScrollView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (pay == null) ...[
                            SegmentedButton<bool>(
                              segments: const [
                                ButtonSegment(
                                    value: false, label: Text('Simulation')),
                                ButtonSegment(
                                    value: true, label: Text('Real payment'))
                              ],
                              selected: {live},
                              onSelectionChanged: (s) => _mode(s.first),
                            ),
                            const SizedBox(height: 16),
                          ],
                          Card(
                              color: live
                                  ? const Color(0xffffedcd)
                                  : const Color(0xffd5f5e7),
                              child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                            live
                                                ? 'Real payment test'
                                                : 'Simulation · no money moves',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium),
                                        const SizedBox(height: 4),
                                        Text(live
                                            ? 'Check the UPI ID with the receiver. Never enter a PIN or password here.'
                                            : 'Explore a UPI request and a sample response without opening another app. Use fictional details.'),
                                      ]))),
                          const SizedBox(height: 12),
                          if (pay == null) _form() else ..._inspect(pay),
                          const SizedBox(height: 16),
                          const ExpansionTile(
                              title: Text('How UPI Intent works'),
                              children: [
                                Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Text(
                                        'A UPI ID identifies the receiver. This lab encodes your fields into a payment link. Real mode requires an eligible account and a trusted UPI app. Some apps require an onboarded merchant or a signed request.\n\nAndroid lists apps that handle the link. A listing does not authenticate an app. Only the selected app receives the request after confirmation. Review the resolved name there.\n\nA callback can be missing or forged. Only an independent bank or provider check can confirm settlement. Never release goods based on this screen.')),
                              ]),
                        ]))),
          )),
        ));
  }

  Widget _form() => Form(
      key: form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!live)
          Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                  onPressed: _sample,
                  icon: const Icon(Icons.auto_fix_high),
                  label: const Text('Use sample data'))),
        for (var i = 0; i < inputs.length; i++)
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: TextFormField(
                controller: inputs[i],
                autocorrect: false,
                enableSuggestions: false,
                keyboardType: i == 2
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : i == 5
                        ? TextInputType.number
                        : TextInputType.text,
                textInputAction: i == inputs.length - 1
                    ? TextInputAction.done
                    : TextInputAction.next,
                decoration: InputDecoration(
                    labelText: labels[i],
                    border: const OutlineInputBorder(),
                    prefixText: i == 2 ? '₹ ' : null,
                    suffixIcon: i == 3
                        ? IconButton(
                            tooltip: 'New reference',
                            onPressed: () => inputs[3].text = newReference(),
                            icon: const Icon(Icons.refresh))
                        : null),
                validator: (text) => PaymentRequest.validate(i, text ?? ''),
              )),
        const SizedBox(height: 8),
        FilledButton(
            onPressed: _buildRequest, child: const Text('Review request')),
      ]));

  List<Widget> _inspect(PaymentRequest pay) {
    final value = report;
    return [
      Row(children: [
        Expanded(
            child: Text('Request inspector',
                style: Theme.of(context).textTheme.titleLarge)),
        TextButton(
            onPressed: busy
                ? null
                : () {
                    setState(_clear);
                    _top();
                  },
            child: const Text('Edit')),
      ]),
      Text('₹${pay.amount} to ${pay.name}\n${pay.vpa}'),
      const SizedBox(height: 8),
      Card(
          child: Padding(
              padding: const EdgeInsets.all(14),
              child: SelectableText(pay.uri))),
      Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
              onPressed: busy
                  ? null
                  : () async {
                      await Clipboard.setData(ClipboardData(text: pay.uri));
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text(
                                'URI copied. Opening a payment link elsewhere can start a real payment.')));
                      }
                    },
              icon: const Icon(Icons.copy),
              label: const Text('Copy URI'))),
      if (live) ...[
        Text('Choose a trusted app',
            style: Theme.of(context).textTheme.titleMedium),
        const Text(
            'Any app can register a link handler. Verify the package before proceeding.'),
        for (final app in apps)
          Card(
            child: ListTile(
              enabled: !busy,
              selected: package == app['package'],
              leading: Icon(package == app['package']
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off),
              title: Text(app['label']!),
              subtitle: Text(app['package']!),
              onTap:
                  busy ? null : () => setState(() => package = app['package']),
            ),
          ),
        TextButton(
            onPressed: busy ? null : _findApps,
            child: const Text('Refresh apps')),
        FilledButton(
            onPressed: busy || package == null ? null : _launch,
            child: const Text('Review real payment')),
      ] else ...[
        Wrap(spacing: 6, children: [
          for (final outcome in [
            Outcome.success,
            Outcome.failure,
            Outcome.pending,
            Outcome.cancelled,
            Outcome.unavailable
          ])
            ChoiceChip(
                label: Text(outcome.label),
                selected: scenario == outcome,
                onSelected: (_) => setState(() {
                      scenario = outcome;
                      report = null;
                      timeline = ['Request prepared'];
                    })),
        ]),
        const SizedBox(height: 8),
        FilledButton(
            onPressed: () => _record(
                IntentReport.simulate(pay, scenario), ['Simulated locally']),
            child: const Text('Run simulation')),
      ],
      if (busy) const LinearProgressIndicator(),
      const SizedBox(height: 16),
      if (value != null)
        Card(
            key: resultKey,
            child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Response inspector',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(
                          '${live ? 'Client result' : 'Simulation'} · ${value.outcome.label}',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 6),
                      const Text('Unverified',
                          style: TextStyle(
                              color: Color(0xff8a3800),
                              fontWeight: FontWeight.bold)),
                      Text(live
                          ? 'Check with the receiver’s bank or provider before retrying or releasing goods.'
                          : 'Fictional result. No money moved.'),
                      if (value.warning != null) Text(value.warning!),
                      const Divider(),
                      if (value.code != null)
                        Text('Android result code  ${value.code}'),
                      for (final entry in value.fields.entries)
                        Text('${entry.key}  ${entry.value}'),
                      if (value.raw.isEmpty)
                        const Text('No raw response')
                      else
                        ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            title: const Text('Raw response'),
                            children: [SelectableText(value.raw)]),
                    ]))),
      const SizedBox(height: 12),
      Text('Transaction timeline',
          style: Theme.of(context).textTheme.titleMedium),
      for (final stage in timeline)
        Padding(
            padding: const EdgeInsets.only(top: 6), child: Text('•  $stage')),
    ];
  }
}
