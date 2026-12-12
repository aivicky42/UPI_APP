enum ExperimentAvailability { available, comingSoon }

class Experiment {
  const Experiment({
    required this.id,
    required this.title,
    required this.phase,
    required this.summary,
    required this.availability,
  });

  final String id;
  final String title;
  final int phase;
  final String summary;
  final ExperimentAvailability availability;
}

const experiments = <Experiment>[
  Experiment(
    id: 'upi-intent',
    title: 'UPI Intent',
    phase: 1,
    summary: 'Construct and inspect a UPI deep link before opening an app.',
    availability: ExperimentAvailability.comingSoon,
  ),
  Experiment(
    id: 'static-qr',
    title: 'Static UPI QR',
    phase: 2,
    summary: 'Explore encoded static payment QR contents and limitations.',
    availability: ExperimentAvailability.comingSoon,
  ),
  Experiment(
    id: 'dynamic-qr',
    title: 'Dynamic UPI QR',
    phase: 3,
    summary: 'Compare local order QR generation with provider verification.',
    availability: ExperimentAvailability.comingSoon,
  ),
  Experiment(
    id: 'manual-verification',
    title: 'Manual merchant verification',
    phase: 4,
    summary: 'Record a merchant-checked payment with an auditable history.',
    availability: ExperimentAvailability.comingSoon,
  ),
  Experiment(
    id: 'provider-simulator',
    title: 'Payment provider simulator',
    phase: 5,
    summary: 'Learn server verification with clearly labelled mock events.',
    availability: ExperimentAvailability.comingSoon,
  ),
  Experiment(
    id: 'razorpay',
    title: 'Razorpay',
    phase: 6,
    summary: 'Investigate the official checkout and verification workflow.',
    availability: ExperimentAvailability.comingSoon,
  ),
  Experiment(
    id: 'cashfree',
    title: 'Cashfree',
    phase: 7,
    summary: 'Compare sandbox checkout and UPI QR capabilities.',
    availability: ExperimentAvailability.comingSoon,
  ),
  Experiment(
    id: 'phonepe',
    title: 'PhonePe',
    phase: 8,
    summary: 'Investigate supported merchant checkout integration.',
    availability: ExperimentAvailability.comingSoon,
  ),
  Experiment(
    id: 'bank',
    title: 'Direct bank integration',
    phase: 9,
    summary: 'Document merchant API availability without assumptions.',
    availability: ExperimentAvailability.comingSoon,
  ),
  Experiment(
    id: 'soundbox',
    title: 'Custom payment soundbox',
    phase: 10,
    summary: 'Explore verified-payment announcements and deduplication.',
    availability: ExperimentAvailability.comingSoon,
  ),
  Experiment(
    id: 'pay-on-delivery',
    title: 'Pay on delivery',
    phase: 11,
    summary: 'Separate collection recording from delivery completion.',
    availability: ExperimentAvailability.comingSoon,
  ),
];
