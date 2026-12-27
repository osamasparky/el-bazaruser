import 'dart:io';

import 'package:zeina/_core/_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';

final filePickerProvider = Provider<FilePickerRepo>((ref) => FilePickerRepo());

class FilePickerRepo {
  /// file_picker 13 can return a content:// file without a local path
  /// (Android Storage Access Framework). Copy those to a temp file so callers
  /// always get a real [File].
  Future<File> _toFile(PlatformFile picked) async {
    final path = picked.path;
    if (path != null) return File(path);
    final dir = await Directory.systemTemp.createTemp('picked_');
    final file = File('${dir.path}/${picked.name}');
    return file.writeAsBytes(await picked.readAsBytes());
  }

  FutureEither<File> pickImage([ImageSource? source]) async {
    return captureImage(source ?? ImageSource.gallery);
  }

  FutureEither<File> pickImageFromGallery() async {
    try {
      final result = await FilePicker.pickFile(type: FileType.image);
      if (result == null) {
        return left(Failure(TR.current.no_image_selected));
      }
      return right(await _toFile(result));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureEither<File> captureImage(ImageSource source) async {
    final imgPicker = ImagePicker();

    final result = await imgPicker.pickImage(source: source);

    try {
      if (result == null) return left(Failure(TR.current.no_image_selected));
      final file = File(result.path);

      return right(file);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureEither<List<File>> pickFiles({List<String>? allowedExtensions}) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
      );

      if (result.isEmpty) {
        return left(Failure(TR.current.no_file_selected));
      }

      final files = await Future.wait(result.map(_toFile));
      return right(files);
    } on PlatformException catch (e) {
      return left(Failure(e.message.toString()));
    } on Exception catch (e) {
      return left(Failure(e.toString()));
    }
  }
}

extension ImageSourceEx on ImageSource {
  IconData get icon {
    switch (this) {
      case ImageSource.camera:
        return Icons.camera_alt_outlined;
      case ImageSource.gallery:
        return Icons.image_outlined;
    }
  }
}
