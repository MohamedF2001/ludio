import 'package:dio/dio.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/book_model.dart';

/// Source de données distante — API Gutendex
abstract class BookRemoteDataSource {
  Future<GutendexResponseModel> getBooks({
    int page = 1,
    String? search,
  });
}

class BookRemoteDataSourceImpl implements BookRemoteDataSource {
  final Dio _dio;

  const BookRemoteDataSourceImpl(this._dio);

  @override
  Future<GutendexResponseModel> getBooks({
    int page = 1,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'languages': AppConstants.languageFr,
        'page': page,
      };

      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final response = await _dio.get(
        AppConstants.booksEndpoint,
        queryParameters: queryParams,
      );

      return GutendexResponseModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      final appException = e.error;
      if (appException is NetworkException) throw appException;
      if (appException is ServerException) throw appException;
      throw NetworkException(e.message ?? 'Erreur réseau');
    } catch (e, stack) {
      FirebaseCrashlytics.instance.recordError(e, stack, reason: 'getBooks');
      throw NetworkException(e.toString());
    }
  }
}
