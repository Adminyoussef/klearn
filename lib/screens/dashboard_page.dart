import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_signature_pad/flutter_signature_pad.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image/image.dart' as prefix0;
import 'package:image_picker/image_picker.dart';
import 'package:klearn/utils/detector_painters.dart';
import 'package:klearn/utils/localization.dart';
import 'package:klearn/widgets/side_drawer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:media_scanner/media_scanner.dart';

class DashboardPage extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(ref.tr(AppStrings.hello)),
      ),
      // body: Container(child: Text('Dashboard')),
      body: OCRScanner(),
      drawer: SideDrawer(),
    );
  }
}

class OCRScanner extends ConsumerStatefulWidget {
  @override
  _OCRScannerState createState() => _OCRScannerState();
}

class _OCRScannerState extends ConsumerState<OCRScanner> {
  File? _imageFile;
  Size? _imageSize;
  dynamic _scanResults;
  Detector _currentDetector = Detector.text;
  final _signPadKey = GlobalKey<SignatureState>();
  ByteData _img = ByteData(0);
  final ImagePicker _imagePicker = ImagePicker();

  final TextRecognizer _recognizer = TextRecognizer();
  Future<void> _getAndScanImage(File? imgFile) async {
    setState(() {
      _imageFile = null;
      _imageSize = null;
    });

    final XFile? pickedFile = (imgFile == null)
        ? await _imagePicker.pickImage(source: ImageSource.gallery)
        : null;
    final File? imageFile = pickedFile != null ? File(pickedFile.path) : imgFile;

    if (imageFile != null) {
      _getImageSize(imageFile);
      _scanImage(imageFile);
    }

    setState(() {
      _imageFile = imageFile;
    });
  }

  Future<void> _getImageSize(File? imageFile) async {
    final Completer<Size> completer = Completer<Size>();
    if (imageFile == null) {
      var imgData = await _signPadKey.currentState?.getData();
      if (imgData != null) {
        completer.complete(Size(
          imgData.width.toDouble(),
          imgData.height.toDouble(),
        ));
      }
    } else {
      final Image image = Image.file(imageFile);
      // final Image image = Image.asset('img/test_text.png');
      image.image.resolve(const ImageConfiguration()).addListener(
        ImageStreamListener((ImageInfo info, bool _) {
          completer.complete(Size(
            info.image.width.toDouble(),
            info.image.height.toDouble(),
          ));
        }),
      );
    }
    final Size imageSize = await completer.future;
    setState(() {
      _imageSize = imageSize;
    });
  }

  Future<void> _scanImage(File? imageFile) async {
    setState(() {
      _scanResults = null;
    });
    InputImage? inputImage;
    if (imageFile != null) {
      inputImage = InputImage.fromFile(imageFile);
    } else {
      var imgData = await _signPadKey.currentState?.getData();
      if (imgData != null) {
        var data = await imgData.toByteData(format: ui.ImageByteFormat.rawRgba);
        if (data != null) {
          final bytes = data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );

          final inputImageData = InputImageMetadata(
            size: Size(imgData.width.toDouble(), imgData.height.toDouble()),
            rotation: InputImageRotation.rotation0deg,
            format: InputImageFormat.nv21,
            bytesPerRow: imgData.width * 4,
          );

          inputImage = InputImage.fromBytes(
            bytes: bytes,
            metadata: inputImageData,
          );
        }
      }
    }
    
    if (inputImage == null) return;
    dynamic results;
    switch (_currentDetector) {
      case Detector.text:
        results = await _recognizer.processImage(inputImage);
        debugPrint((results as RecognizedText)
            .blocks
            .map((block) => block.text)
            .join(','));
        break;
      default:
        return;
    }

    setState(() {
      _scanResults = results;
    });
  }

  CustomPaint? _buildResults(Size? imageSize, dynamic results) {
    CustomPainter? painter;

    switch (_currentDetector) {
      case Detector.text:
        if (_imageSize != null && results != null) {
          painter = TextDetectorPainter(_imageSize!, results);
        }
        break;
      default:
        break;
    }

    if (painter == null) return null;
    return CustomPaint(
      painter: painter,
    );
  }

  Widget _buildImage() {
    if (_imageFile == null) return Container();
    return Container(
      constraints: const BoxConstraints.expand(),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: Image.file(_imageFile!).image,
          fit: BoxFit.fill,
        ),
      ),
      child: _imageSize == null || _scanResults == null
          ? const Center(
              child: Text(
                'Scanning...',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 30.0,
                ),
              ),
            )
          : _buildResults(_imageSize, _scanResults) ?? Container(),
    );
  }

  Future<bool> _ensureGalleryPermission() async {
    if (Platform.isAndroid) {
      final photosStatus = await Permission.photos.request();
      if (photosStatus.isGranted) return true;
      final storageStatus = await Permission.storage.request();
      return storageStatus.isGranted;
    } else if (Platform.isIOS) {
      final photosStatus = await Permission.photos.request();
      if (photosStatus.isGranted || photosStatus.isLimited) return true;
      final mediaStatus = await Permission.mediaLibrary.request();
      return mediaStatus.isGranted;
    }
    return true;
  }


  Future<Directory> _boardDirectory() async {
    Directory? baseDir;
    try {
      baseDir = await getExternalStorageDirectory();
    } catch (_) {
      baseDir = null;
    }
    baseDir ??= await getApplicationDocumentsDirectory();
    final targetDir = Directory('${baseDir.path}/KLearnBoards');
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }
    return targetDir;
  }

  Future<File?> _saveDrawing(ByteData data, List<int> pngData) async {
    final hasPermission = await _ensureGalleryPermission();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ref.tr(AppStrings.boardSaveError))),
        );
      }
      return null;
    }
    try {
      Directory? galleryDir;
      if (Platform.isAndroid) {
        // Android: Save to DCIM/Camera (visible in gallery)
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          // Get the root storage path
          String storagePath = externalDir.path;
          // Remove /Android/data/... to get root
          if (storagePath.contains('/Android/data/')) {
            storagePath = storagePath.split('/Android/data/')[0];
          } else if (storagePath.contains('/Android/')) {
            storagePath = storagePath.split('/Android/')[0];
          }
          
          // Try DCIM/Camera first (most visible in gallery)
          final dcimPath = '$storagePath/DCIM/Camera';
          final dcimDir = Directory(dcimPath);
          try {
            if (!await dcimDir.exists()) {
              await dcimDir.create(recursive: true);
            }
            galleryDir = dcimDir;
          } catch (e) {
            // If DCIM fails, try Pictures
            final picturesPath = '$storagePath/Pictures';
            final picturesDir = Directory(picturesPath);
            try {
              if (!await picturesDir.exists()) {
                await picturesDir.create(recursive: true);
              }
              galleryDir = picturesDir;
            } catch (e2) {
              // Fallback to app directory
            }
          }
        }
      } else if (Platform.isIOS) {
        // iOS: Save to app documents (accessible via Files app)
        galleryDir = await getApplicationDocumentsDirectory();
        galleryDir = Directory('${galleryDir.path}/KLearn');
      }
      
      galleryDir ??= await _boardDirectory();
      if (!await galleryDir.exists()) {
        await galleryDir.create(recursive: true);
      }
      
      final filename =
          'KLearn_${DateTime.now().millisecondsSinceEpoch.toString()}.png';
      final file = File('${galleryDir.path}/$filename');
      await file.writeAsBytes(pngData, flush: true);
      
      // Scan the file to make it visible in gallery (Android)
      if (Platform.isAndroid) {
        try {
          await MediaScanner.loadMedia(path: file.path);
        } catch (e) {
          // Continue even if scan fails - file is still saved
        }
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(ref.tr(AppStrings.boardSaved))),
        );
      }
      return file;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${ref.tr(AppStrings.boardSaveError)}: $e')),
        );
      }
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context)
        .textTheme
        .titleLarge
        ?.copyWith(fontWeight: FontWeight.bold);
    return _imageFile == null
        ? Center(
            child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Text(ref.tr(AppStrings.boardTitle), style: titleStyle),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Signature(
                      color: Colors.black, // Color of the drawing path
                      strokeWidth: 5.0, // with
                      onSign: () {
                        final sign = _signPadKey.currentState;
                        debugPrint(
                            '${sign?.points.length ?? 0} points in the signature');
                      },
                      // backgroundPainter: _WatermarkPaint("2.0", "2.0"),
                      backgroundPainter: null,
                      key: _signPadKey,
                    ),
                  ),
                  color: Colors.black12,
                ),
              ),
              _img.buffer.lengthInBytes == 0
                  ? Container()
                  : LimitedBox(
                      maxHeight: 200.0,
                      child: Image.memory(_img.buffer.asUint8List())),
              Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MaterialButton(
                          color: Colors.green,
                          onPressed: () async {
                            final sign = _signPadKey.currentState;

                            //retrieve image data, do whatever you want with it (send to server, save locally...)
                            final image = await sign?.getData();
                            if (image != null) {
                              var data = await image.toByteData(
                                  format: ui.ImageByteFormat.rawRgba);
                              if (data != null) {
                                var bytes = data.buffer.asUint8List(
                                  data.offsetInBytes,
                                  data.lengthInBytes,
                                );
                                // Convert RGBA to Image with white background
                                var img = prefix0.Image.fromBytes(
                                    width: image.width,
                                    height: image.height,
                                    bytes: bytes.buffer,
                                    format: prefix0.Format.uint8,
                                    numChannels: 4);
                                // Create a new image with white background
                                var finalImg = prefix0.Image(width: image.width, height: image.height);
                                // Fill with white background
                                for (int y = 0; y < finalImg.height; y++) {
                                  for (int x = 0; x < finalImg.width; x++) {
                                    finalImg.setPixel(x, y, prefix0.ColorRgb8(255, 255, 255));
                                  }
                                }
                                // Composite the drawing on top (blend mode: alpha)
                                for (int y = 0; y < img.height; y++) {
                                  for (int x = 0; x < img.width; x++) {
                                    final pixel = img.getPixel(x, y);
                                    final r = pixel.r.toInt();
                                    final g = pixel.g.toInt();
                                    final b = pixel.b.toInt();
                                    final a = pixel.a.toInt();
                                    if (a > 0) {
                                      // Blend with white background based on alpha
                                      final alpha = a / 255.0;
                                      final finalR = (255 * (1 - alpha) + r * alpha).round();
                                      final finalG = (255 * (1 - alpha) + g * alpha).round();
                                      final finalB = (255 * (1 - alpha) + b * alpha).round();
                                      finalImg.setPixel(x, y, prefix0.ColorRgb8(finalR, finalG, finalB));
                                    }
                                  }
                                }
                                var png = prefix0.encodePng(finalImg);
                                sign?.clear();
                                final File? file =
                                    await _saveDrawing(data, png);
                                if (file != null) {
                                  _getAndScanImage(file);
                                }
                                // await _getImageSize(null);
                                // await _scanImage(null);
                                final encoded =
                                    base64.encode(data.buffer.asUint8List(
                                      data.offsetInBytes,
                                      data.lengthInBytes,
                                    ));
                                setState(() {
                                  _img = data;
                                });
                                // debugPrint("onPressed " + encoded);
                              }
                            }
                          },
                          child: Text(ref.tr(AppStrings.save))),
                      const SizedBox(width: 12),
                      MaterialButton(
                          color: Colors.grey,
                          onPressed: () {
                            final sign = _signPadKey.currentState;
                            sign?.clear();
                            setState(() {
                              _img = ByteData(0);
                            });
                            debugPrint("cleared");
                          },
                          child: Text(ref.tr(AppStrings.clear))),
                    ],
                  ),
                ],
              ),
            ],
          ))
        : _buildImage();
  }

  @override
  void dispose() {
    _recognizer.close();
    super.dispose();
  }
}

class _WatermarkPaint extends CustomPainter {
  final String price;
  final String watermark;

  _WatermarkPaint(this.price, this.watermark);

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 10.8,
        Paint()..color = Colors.blue);
  }

  @override
  bool shouldRepaint(_WatermarkPaint oldDelegate) {
    return oldDelegate != this;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _WatermarkPaint &&
          runtimeType == other.runtimeType &&
          price == other.price &&
          watermark == other.watermark;

  @override
  int get hashCode => price.hashCode ^ watermark.hashCode;
}
