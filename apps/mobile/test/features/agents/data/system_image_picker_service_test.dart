import 'dart:io';

import 'package:docagents/core/errors/failure.dart';
import 'package:docagents/features/agents/data/services/system_image_picker_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

class MockImagePicker extends Mock implements ImagePicker {}

class MockImageCropper extends Mock implements ImageCropper {}

void main() {
  late MockImagePicker picker;
  late MockImageCropper cropper;
  late SystemImagePickerService service;
  late Directory dir;

  setUpAll(() => registerFallbackValue(ImageSource.gallery));

  setUp(() {
    picker = MockImagePicker();
    cropper = MockImageCropper();
    service = SystemImagePickerService(picker: picker, cropper: cropper);
    dir = Directory.systemTemp.createTempSync('docagents-image-');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  void pickerReturns(XFile? file) => when(
    () => picker.pickImage(
      source: any(named: 'source'),
      maxWidth: any(named: 'maxWidth'),
      maxHeight: any(named: 'maxHeight'),
      imageQuality: any(named: 'imageQuality'),
      requestFullMetadata: any(named: 'requestFullMetadata'),
    ),
  ).thenAnswer((_) async => file);

  void cropperReturns(CroppedFile? file) => when(
    () => cropper.cropImage(
      sourcePath: any(named: 'sourcePath'),
      maxWidth: any(named: 'maxWidth'),
      maxHeight: any(named: 'maxHeight'),
      aspectRatio: any(named: 'aspectRatio'),
      uiSettings: any(named: 'uiSettings'),
    ),
  ).thenAnswer((_) async => file);

  test(
    'elige de la galería, reduce, recorta en cuadrado y lee los bytes',
    () async {
      final original = File('${dir.path}/foto.heic')..writeAsBytesSync([9]);
      final cropped = File('${dir.path}/recorte.jpg')
        ..writeAsBytesSync([0xff, 0xd8, 0xff, 7]);
      pickerReturns(XFile(original.path));
      cropperReturns(CroppedFile(cropped.path));

      final image = await service.pickSquareImage();

      expect(image!.bytes, [0xff, 0xd8, 0xff, 7]);
      expect(image.fileName, 'imagen-agente.jpg');
      verify(
        () => picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 2048,
          maxHeight: 2048,
          imageQuality: 90,
          requestFullMetadata: false,
        ),
      ).called(1);
      final crop =
          verify(
                () => cropper.cropImage(
                  sourcePath: original.path,
                  maxWidth: 1024,
                  maxHeight: 1024,
                  aspectRatio: captureAny(named: 'aspectRatio'),
                  uiSettings: any(named: 'uiSettings'),
                ),
              ).captured.single
              as CropAspectRatio;
      expect((crop.ratioX, crop.ratioY), (1.0, 1.0));
    },
  );

  test('si cancela en la galería no abre el recorte', () async {
    pickerReturns(null);
    expect(await service.pickSquareImage(), isNull);
    verifyNever(() => cropper.cropImage(sourcePath: any(named: 'sourcePath')));
  });

  test('si cancela en el recorte devuelve null', () async {
    final original = File('${dir.path}/foto.jpg')..writeAsBytesSync([1]);
    pickerReturns(XFile(original.path));
    cropperReturns(null);
    expect(await service.pickSquareImage(), isNull);
  });

  test('sin permiso → Failure IMAGE_PICKER_UNAVAILABLE', () async {
    when(
      () => picker.pickImage(
        source: any(named: 'source'),
        maxWidth: any(named: 'maxWidth'),
        maxHeight: any(named: 'maxHeight'),
        imageQuality: any(named: 'imageQuality'),
        requestFullMetadata: any(named: 'requestFullMetadata'),
      ),
    ).thenThrow(PlatformException(code: 'photo_access_denied'));

    await expectLater(
      service.pickSquareImage(),
      throwsA(
        isA<RejectedFailure>().having(
          (f) => f.code,
          'code',
          'IMAGE_PICKER_UNAVAILABLE',
        ),
      ),
    );
  });
}
