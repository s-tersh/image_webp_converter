class ImageInfo {
  final int width;
  final int height;
  double? aspect;

  ImageInfo({
    required this.width,
    required this.height,
  });

  double getAspect() {
    return width / height;
  }
}