import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class CloudinaryUploadResult {
  const CloudinaryUploadResult({
    required this.secureUrl,
    required this.publicId,
    required this.resourceType,
    this.width,
    this.height,
    this.duration,
    this.bytes,
    this.format,
  });

  final String secureUrl;
  final String publicId;
  final String resourceType;
  final int? width;
  final int? height;
  final double? duration;
  final int? bytes;
  final String? format;

  factory CloudinaryUploadResult.fromJson(Map<String, dynamic> json) {
    return CloudinaryUploadResult(
      secureUrl: json['secure_url']?.toString() ?? '',
      publicId: json['public_id']?.toString() ?? '',
      resourceType: json['resource_type']?.toString() ?? '',
      width: json['width'] is int ? json['width'] as int : null,
      height: json['height'] is int ? json['height'] as int : null,
      duration: json['duration'] is num
          ? (json['duration'] as num).toDouble()
          : null,
      bytes: json['bytes'] is int ? json['bytes'] as int : null,
      format: json['format']?.toString(),
    );
  }
}

class CloudinaryClient {
  CloudinaryClient({
    Dio? dio,
    String? cloudName,
    String? uploadPreset,
    this.folder = 'garage_hub',
  })  : _dio = dio ?? Dio(),
        cloudName = cloudName ?? dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '',
        uploadPreset = uploadPreset ?? dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? '';

  final Dio _dio;
  final String cloudName;
  final String uploadPreset;
  final String folder;

  bool get isConfigured =>
      cloudName.trim().isNotEmpty && uploadPreset.trim().isNotEmpty;

  Future<CloudinaryUploadResult> uploadImage(
    File file, {
    String? folderPath,
    String? publicId,
  }) {
    return _uploadFile(
      file,
      resourceType: 'image',
      folderPath: folderPath,
      publicId: publicId,
    );
  }

  Future<CloudinaryUploadResult> uploadImageBytes(
    Uint8List bytes, {
    required String fileName,
    String? folderPath,
    String? publicId,
  }) {
    return _uploadBytes(
      bytes,
      fileName: fileName,
      resourceType: 'image',
      folderPath: folderPath,
      publicId: publicId,
    );
  }

  Future<CloudinaryUploadResult> uploadVideo(
    File file, {
    String? folderPath,
    String? publicId,
  }) {
    return _uploadFile(
      file,
      resourceType: 'video',
      folderPath: folderPath,
      publicId: publicId,
    );
  }

  String buildViewUrl({
    required String publicId,
    required String resourceType,
    String? format,
  }) {
    final String normalizedFormat =
        format == null || format.isEmpty ? '' : '.$format';
    return 'https://res.cloudinary.com/$cloudName/$resourceType/upload/$publicId$normalizedFormat';
  }

  Future<CloudinaryUploadResult> _uploadFile(
    File file, {
    required String resourceType,
    String? folderPath,
    String? publicId,
  }) async {
    if (!isConfigured) {
      throw StateError(
        'Cloudinary is not configured. Add CLOUDINARY_CLOUD_NAME and CLOUDINARY_UPLOAD_PRESET to .env.',
      );
    }

    final String fileName = file.uri.pathSegments.isNotEmpty
        ? file.uri.pathSegments.last
        : 'upload_file';

    final FormData formData = FormData.fromMap(<String, dynamic>{
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
      'upload_preset': uploadPreset,
      'folder': folderPath ?? folder,
      if (publicId != null && publicId.isNotEmpty) 'public_id': publicId,
    });

    final Response<dynamic> response = await _dio.post<dynamic>(
      'https://api.cloudinary.com/v1_1/$cloudName/$resourceType/upload',
      data: formData,
      options: Options(
        headers: <String, String>{
          HttpHeaders.contentTypeHeader: 'multipart/form-data',
        },
      ),
    );

    if (response.statusCode == null ||
        response.statusCode! < 200 ||
        response.statusCode! >= 300 ||
        response.data is! Map<String, dynamic>) {
      throw StateError('Cloudinary upload failed.');
    }

    return CloudinaryUploadResult.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<CloudinaryUploadResult> _uploadBytes(
    Uint8List bytes, {
    required String fileName,
    required String resourceType,
    String? folderPath,
    String? publicId,
  }) async {
    if (!isConfigured) {
      throw StateError(
        'Cloudinary is not configured. Add CLOUDINARY_CLOUD_NAME and CLOUDINARY_UPLOAD_PRESET to .env.',
      );
    }

    final FormData formData = FormData.fromMap(<String, dynamic>{
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
      'upload_preset': uploadPreset,
      'folder': folderPath ?? folder,
      if (publicId != null && publicId.isNotEmpty) 'public_id': publicId,
    });

    final Response<dynamic> response = await _dio.post<dynamic>(
      'https://api.cloudinary.com/v1_1/$cloudName/$resourceType/upload',
      data: formData,
      options: Options(
        headers: <String, String>{
          HttpHeaders.contentTypeHeader: 'multipart/form-data',
        },
      ),
    );

    if (response.statusCode == null ||
        response.statusCode! < 200 ||
        response.statusCode! >= 300 ||
        response.data is! Map<String, dynamic>) {
      throw StateError('Cloudinary upload failed.');
    }

    return CloudinaryUploadResult.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}
