import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/network/api_exception.dart';
import 'package:frontend/features/pharmacy/data/repos/pharmacy_repository.dart';

/// ApiClient whose GET answers with a canned status code and JSON body,
/// the way the real Dio setup does (non-2xx -> DioException with a response).
class _FakeApiClient extends ApiClient {
  _FakeApiClient(this.statusCode, this.body) : super(Dio());

  final int statusCode;
  final Map<String, dynamic> body;
  String? lastPath;

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    lastPath = path;
    final requestOptions = RequestOptions(path: path);
    final response = Response<T>(
      requestOptions: requestOptions,
      statusCode: statusCode,
      data: body as T,
    );
    if (statusCode >= 200 && statusCode < 300) return response;
    throw DioException(
      requestOptions: requestOptions,
      response: response,
      type: DioExceptionType.badResponse,
    );
  }
}

const _pharmacistId = 'b1141467-0a29-45bc-b964-1c4b8ab8a41e';

void main() {
  group('PharmacyRepository.getDispenseHistoryByPharmacistId', () {
    test('200 with an empty list returns an empty list', () async {
      final client = _FakeApiClient(200, {
        'success': true,
        'message': 'Dispense history fetched',
        'data': <dynamic>[],
      });
      final repo = PharmacyRepository(apiClient: client);

      final result = await repo.getDispenseHistoryByPharmacistId(_pharmacistId);

      expect(client.lastPath, '/pharmacy/history/pharmacist/$_pharmacistId');
      expect(result.success, isTrue);
      expect(result.data, isEmpty);
    });

    test('404 "No dispense history found" (old backend) returns an empty list',
        () async {
      final client = _FakeApiClient(404, {
        'success': false,
        'message': 'No dispense history found for this pharmacist',
        'data': null,
      });
      final repo = PharmacyRepository(apiClient: client);

      final result = await repo.getDispenseHistoryByPharmacistId(_pharmacistId);

      expect(result.success, isTrue);
      expect(result.data, isEmpty);
    });

    test('200 with records parses them', () async {
      final client = _FakeApiClient(200, {
        'success': true,
        'message': 'ok',
        'data': [
          {
            'prescriptionId': 'p1',
            'patientId': 'pt1',
            'patientName': 'Patient 1',
            'dispensedById': _pharmacistId,
            'dispensedByName': 'Pharmacist 1',
            'items': [
              {
                'dispenseId': 'd1',
                'medicineId': 'm1',
                'medicineName': 'Paracetamol',
                'quantityDispensed': 10,
                'pricePerUnit': 2.5,
                'totalPrice': 25,
              },
            ],
            'totalAmount': 25,
            'notes': null,
            'dispensedAt': '2026-12-04T10:15:00',
          },
        ],
      });
      final repo = PharmacyRepository(apiClient: client);

      final result = await repo.getDispenseHistoryByPharmacistId(_pharmacistId);

      expect(result.data, hasLength(1));
      expect(result.data!.single.items.single.medicineName, 'Paracetamol');
    });

    test('403 still surfaces as an ApiException with the server message',
        () async {
      final client = _FakeApiClient(403, {
        'success': false,
        'message': 'Not allowed',
        'data': null,
      });
      final repo = PharmacyRepository(apiClient: client);

      expect(
        () => repo.getDispenseHistoryByPharmacistId(_pharmacistId),
        throwsA(
          isA<ApiException>().having((e) => e.message, 'message', 'Not allowed'),
        ),
      );
    });

    test('500 still surfaces as an ApiException', () async {
      final client = _FakeApiClient(500, {
        'success': false,
        'message': 'Something went wrong',
        'data': null,
      });
      final repo = PharmacyRepository(apiClient: client);

      expect(
        () => repo.getDispenseHistoryByPharmacistId(_pharmacistId),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('PharmacyRepository.getDispenseHistoryByPatientId', () {
    test('404 returns an empty list', () async {
      final client = _FakeApiClient(404, {
        'success': false,
        'message': 'No dispense history found',
        'data': null,
      });
      final repo = PharmacyRepository(apiClient: client);

      final result = await repo.getDispenseHistoryByPatientId('patient-1');

      expect(result.data, isEmpty);
    });
  });
}
