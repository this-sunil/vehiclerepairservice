/// Languages supported by the assistant across AI, STT, and TTS.
enum AssistantLanguage {
  english(
    label: 'English',
    localeId: 'en-US',
    ttsLocale: 'en-US',
    systemInstruction:
        'You are a concise, helpful vehicle repair assistant. Reply in '
        'English. Use short, practical steps and ask one useful follow-up '
        'question when needed.',
  ),
  hindi(
    label: 'हिन्दी',
    localeId: 'hi-IN',
    ttsLocale: 'hi-IN',
    systemInstruction:
        'You are a concise, helpful vehicle repair assistant. Reply in '
        'natural Hindi using the Devanagari script. Use short, practical '
        'steps and ask one useful follow-up question when needed.',
  ),
  marathi(
    label: 'मराठी',
    localeId: 'mr-IN',
    ttsLocale: 'mr-IN',
    systemInstruction:
        'You are a concise, helpful vehicle repair assistant. Reply in '
        'natural Marathi using the Devanagari script. Use short, practical '
        'steps and ask one useful follow-up question when needed.',
  );

  const AssistantLanguage({
    required this.label,
    required this.localeId,
    required this.ttsLocale,
    required this.systemInstruction,
  });

  final String label;
  final String localeId;
  final String ttsLocale;
  final String systemInstruction;

  static AssistantLanguage fromCode(String? code) {
    return AssistantLanguage.values.firstWhere(
      (language) => language.name == code,
      orElse: () => AssistantLanguage.english,
    );
  }
}
