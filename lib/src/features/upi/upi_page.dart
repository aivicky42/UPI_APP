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
  String? selectedApp;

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
    selectedApp = null;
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
    if (busy || request != null) return;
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
    final pay = request;
    if (!live || busy || pay == null) return;
    setState(() {
      busy = true;
      selectedApp = null;
      report = null;
    });
    List<Map<String, String>> items;
    try {
      final found =
          await channel.invokeListMethod<dynamic>('apps', {'uri': pay.uri});
      items = (found ?? [])
          .map((item) => Map<String, String>.from(item as Map))
          .where((a) => a['package']?.isNotEmpty == true)
          .toList();
    } on Exception {
      items = [];
    }
    if (!mounted) return;
    if (items.isEmpty) {
      _record(
          const IntentReport(Outcome.unavailable,
              warning:
                  'No compatible UPI app found. Install or enable a trusted app, then try again.'),
          ['App discovery failed']);
      return;
    }
    setState(() => busy = false);
    var picked = false;
    final app = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
          top: false,
          child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheet).height * 0.78),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Flexible(
                    child: ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                      Text('Choose a UPI app',
                          style: Theme.of(sheet).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Card(
                          color: const Color(0xffd5f5e7),
                          child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('₹${pay.amount}',
                                        style: Theme.of(sheet)
                                            .textTheme
                                            .headlineMedium),
                                    Text(pay.name,
                                        style: Theme.of(sheet)
                                            .textTheme
                                            .titleMedium),
                                    Text(pay.vpa),
                                    if (pay.note.isNotEmpty) Text(pay.note),
                                    Text('Ref ${pay.reference}'),
                                  ]))),
                      const SizedBox(height: 12),
                      const Text(
                          'Tap a trusted app to open this real payment request. Verify the receiver and amount in that app before approving.'),
                      const SizedBox(height: 8),
                      for (final item in items)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                              child:
                                  Icon(Icons.account_balance_wallet_outlined)),
                          title: Text(item['label'] ?? item['package']!,
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text(item['package']!),
                          trailing: const Icon(Icons.open_in_new),
                          onTap: () {
                            if (picked ||
                                ModalRoute.of(sheet)?.isCurrent != true) {
                              return;
                            }
                            picked = true;
                            Navigator.pop(sheet, item);
                          },
                        ),
                    ])),
                TextButton(
                    onPressed: () {
                      if (!picked && ModalRoute.of(sheet)?.isCurrent == true) {
                        picked = true;
                        Navigator.pop(sheet);
                      }
                    },
                    child: const Text('Cancel')),
              ]))),
    );
    if (!mounted) return;
    if (app == null) {
      _record(
          const IntentReport(Outcome.cancelled,
              warning: 'No payment app was opened.'),
          ['App selection cancelled']);
      return;
    }
    setState(() {
      busy = true;
      selectedApp = app['label'] ?? app['package'];
      timeline = ['Request prepared', 'App selected'];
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
        canPop: !busy || selectedApp != null,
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
                                                ? 'Real payment'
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
            onPressed: _buildRequest,
            child: Text(live ? 'Make payment' : 'Review request')),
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
        if (busy)
          Text(selectedApp == null
              ? 'Finding UPI apps…'
              : 'Waiting for $selectedApp to return…'),
        if (!busy && selectedApp == null)
          FilledButton(onPressed: _findApps, child: const Text('Make payment')),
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
                      if (live && selectedApp != null)
                        Text('$selectedApp · ₹${pay.amount} to ${pay.vpa}'),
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
                            initiallyExpanded: live,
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
