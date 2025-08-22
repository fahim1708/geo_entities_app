import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

Future<File> resizeImageFile(File file, {int width = 800, int height = 600}) async {
  final bytes = await file.readAsBytes();
  img.Image? image = img.decodeImage(bytes);
  if (image == null) return file;
  img.Image resized =
      img.copyResize(image, width: width, height: height, interpolation: img.Interpolation.average);

  final tempDir = await getTemporaryDirectory();
  final outPath = p.join(tempDir.path, 'resized_${DateTime.now().millisecondsSinceEpoch}.jpg');
  final outFile = File(outPath);
  await outFile.writeAsBytes(img.encodeJpg(resized, quality: 85));
  return outFile;
}
