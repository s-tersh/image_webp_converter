class ConversionTask {
  final String inputPath;
  final String outputPath;
  final String fileName;
  ConversionStatus status;
  double progress;
  String? error;

  ConversionTask({
    required this.inputPath,
    required this.outputPath,
    required this.fileName,
    this.status = ConversionStatus.pending,
    this.progress = 0.0,
    this.error,
  });
}

enum ConversionStatus {
  pending,
  converting,
  completed,
  failed,
}