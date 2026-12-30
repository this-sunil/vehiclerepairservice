import 'package:equatable/equatable.dart';

class SpeechResult extends Equatable {
  const SpeechResult({required this.text, required this.isFinal});

  final String text;
  final bool isFinal;

  @override
  List<Object?> get props => [text, isFinal];
}
