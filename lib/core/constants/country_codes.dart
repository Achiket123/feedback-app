/// Dial code entry for custom phone fields.
class CountryCode {
  const CountryCode({
    required this.dialCode,
    required this.country,
  });

  final String dialCode;
  final String country;

  String get displayLabel => '$dialCode $country';
}

/// Bundled list of common international dial codes for phone fields.
class CountryCodes {
  const CountryCodes._();

  static const String defaultCode = '+91';

  static const List<CountryCode> all = <CountryCode>[
    CountryCode(dialCode: '+91', country: 'India'),
    CountryCode(dialCode: '+1', country: 'USA/Canada'),
    CountryCode(dialCode: '+44', country: 'UK'),
    CountryCode(dialCode: '+61', country: 'Australia'),
    CountryCode(dialCode: '+49', country: 'Germany'),
    CountryCode(dialCode: '+33', country: 'France'),
    CountryCode(dialCode: '+81', country: 'Japan'),
    CountryCode(dialCode: '+971', country: 'UAE'),
    CountryCode(dialCode: '+65', country: 'Singapore'),
    CountryCode(dialCode: '+27', country: 'South Africa'),
  ];

  static bool containsDialCode(String dialCode) {
    return all.any((entry) => entry.dialCode == dialCode);
  }
}
