import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_webp_converter/models/conversion_setting.dart';
import 'package:image/image.dart' as img;
import 'package:image_compression_flutter/image_compression_flutter.dart';

class ConversionScreen extends StatefulWidget {
  const ConversionScreen({super.key, required this.file, required this.imagePath});

  final File file;
  final String imagePath;

  @override
  State<ConversionScreen> createState() => _ConversionScreenState();
}

class _ConversionScreenState extends State<ConversionScreen> {
  var settings = ConversionSetting(width: 800, height: 600, quality: 60);
  late double initialAspect;

  final Map<String, TextEditingController> _controllers = {
    "width": TextEditingController(),
    "height": TextEditingController(),
    "quality": TextEditingController()
  };

  @override
  void initState() {
    super.initState();
    _getImageInfo();    
  }

  Future<void> _getImageInfo() async {
    img.Image image = await _decodeImage(widget.file);
    initialAspect = image.width / image.height;

    setState(() {
      settings.width = image.width;
      settings.height = image.height;

      _controllers["width"]!.text = settings.width.toString();
      _controllers["height"]!.text = settings.height.toString();
      _controllers["quality"]!.text = settings.quality.toString();
    });
  }

  Future<img.Image> _decodeImage(File file) async {
    List<int> imgBase64 = widget.file.readAsBytesSync();
    String imgString = base64Encode(imgBase64);
    Uint8List uint8list = base64.decode(imgString);

    // final bytes = widget.file.readAsBytesSync();
    return img.decodeImage(uint8list)!;
  }

  Future<Uint8List> _resizeImage(img.Image image) async {
    var resized = img.copyResize(
      image,
      width: int.parse(_controllers["width"]!.text),
      height: int.parse(_controllers["height"]!.text),
      // maintainAspect: true,
      interpolation: img.Interpolation.average,
    );

    return img.encodePng(resized);
  }

  Future<ImageFile> _compressImage(Uint8List bytes, String path) async {
    ImageFile imgFile = ImageFile(
      filePath: path,
      rawBytes: bytes,
    );

    final config = Configuration(
      quality: int.parse(_controllers["quality"]!.text) 
    );

    final param = ImageFileConfiguration(input: imgFile, config: config);
    return await compressor.compress(param);
  }

  Future<void> _convertImage() async {
    // get output path
    String? outpath = await _pickOutput();
    if(outpath == null) return;

    // decode
    img.Image image = await _decodeImage(widget.file);
    
    // resize
    Uint8List resized = await _resizeImage(image);

    // compress
    ImageFile output = await _compressImage(resized, widget.file.path);
    
    await _saveImage(output, outpath);

    Navigator.of(context).pop();
  }

  Future<String?> _pickOutput() {
    return FilePicker.platform.saveFile(fileName: 'converted_file.webp', type: FileType.custom, allowedExtensions: ['webp']);
  }

  Future<void> _saveImage(ImageFile image, String path) async {
    File file = File(path);
    file.writeAsBytesSync(image.rawBytes);
  }

  void _onChangeWidth(String value) {
    _controllers["height"]!.text = (int.parse(value) / initialAspect).round().toString();
  }

  void _onChangeHeight(String value) {
    _controllers["width"]!.text = (int.parse(value) * initialAspect).round().toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsetsGeometry.all(16.0),
          child: Column(
            spacing: 16.0,
            children: [
              Image.file(widget.file),
              Column(
                spacing: 16.0,
                children: [
                  Text("Settings"),
                  Row(
                    spacing: 16.0,
                    children: [
                      Flexible(
                        child: TextFormField(
                          controller: _controllers["width"],
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: UnderlineInputBorder(),
                            labelText: "Width",
                            hintText: "800",
                          ),
                          onChanged: _onChangeWidth,
                        ),
                      ),
                      Flexible(
                        child: TextFormField(
                          controller: _controllers["height"],
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: UnderlineInputBorder(),
                            labelText: "Height",
                            hintText: "600",
                          ),
                          onChanged: _onChangeHeight,
                        ),
                      ),
                      Flexible(
                        child: TextFormField(
                          controller: _controllers["quality"],
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: UnderlineInputBorder(),
                            labelText: "Quality",
                            hintText: "80",
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text("Image aspect: ${(settings.width / settings.height).toStringAsFixed(2)}"),
                  TextButton(onPressed: _convertImage, child: Text("Convert")),
                  TextButton(onPressed: () {
                    Navigator.pop(context);
                  }, child: Text("Cancel"))
                ],
              )
            ],
          ),
        ),
      )
    );
  }
}