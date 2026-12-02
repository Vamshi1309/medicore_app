// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radiologist_lab_reports_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Reports uploaded by the signed-in radiologist. Radiologist screens only.

@ProviderFor(radiologistLabReports)
final radiologistLabReportsProvider = RadiologistLabReportsProvider._();

/// Reports uploaded by the signed-in radiologist. Radiologist screens only.

final class RadiologistLabReportsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LabReportResponse>>,
          List<LabReportResponse>,
          FutureOr<List<LabReportResponse>>
        >
    with
        $FutureModifier<List<LabReportResponse>>,
        $FutureProvider<List<LabReportResponse>> {
  /// Reports uploaded by the signed-in radiologist. Radiologist screens only.
  RadiologistLabReportsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'radiologistLabReportsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$radiologistLabReportsHash();

  @$internal
  @override
  $FutureProviderElement<List<LabReportResponse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LabReportResponse>> create(Ref ref) {
    return radiologistLabReports(ref);
  }
}

String _$radiologistLabReportsHash() =>
    r'e5a35987a58f739c50fd55aba104688826d5b6d5';

/// Upload action state for a new lab report. Radiologist screens only.

@ProviderFor(RadiologistCreateLabReport)
final radiologistCreateLabReportProvider =
    RadiologistCreateLabReportProvider._();

/// Upload action state for a new lab report. Radiologist screens only.
final class RadiologistCreateLabReportProvider
    extends
        $AsyncNotifierProvider<RadiologistCreateLabReport, LabReportResponse?> {
  /// Upload action state for a new lab report. Radiologist screens only.
  RadiologistCreateLabReportProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'radiologistCreateLabReportProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$radiologistCreateLabReportHash();

  @$internal
  @override
  RadiologistCreateLabReport create() => RadiologistCreateLabReport();
}

String _$radiologistCreateLabReportHash() =>
    r'b223f75a005aba7463265f0e1c2747414a5dceb3';

/// Upload action state for a new lab report. Radiologist screens only.

abstract class _$RadiologistCreateLabReport
    extends $AsyncNotifier<LabReportResponse?> {
  FutureOr<LabReportResponse?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<LabReportResponse?>, LabReportResponse?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<LabReportResponse?>, LabReportResponse?>,
              AsyncValue<LabReportResponse?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
