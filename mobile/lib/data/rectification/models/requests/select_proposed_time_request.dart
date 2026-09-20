import 'package:json_annotation/json_annotation.dart';

part 'select_proposed_time_request.g.dart';

/// JSON body shared by `POST /rectification/:id/apply` and
/// `POST /rectification/:id/swap` — both select one previously proposed
/// candidate by id.
///
/// The Dart field is named `selectedTimeId` to match the backend's
/// `ApplyRectificationDto`/`SwapRectificationDto` exactly: the global
/// `ValidationPipe` runs `forbidNonWhitelisted: true`, so any other wire key
/// (e.g. the domain's own `proposedTimeId` naming) is a guaranteed 400. The
/// domain interface keeps its `proposedTimeId` name; the repository maps it
/// onto this field at the boundary.
@JsonSerializable()
class SelectProposedTimeRequest {
  const SelectProposedTimeRequest({required this.selectedTimeId});

  /// Id of the proposed-time candidate being applied or swapped in, under
  /// `selectedTimeId`.
  final String selectedTimeId;

  Map<String, dynamic> toJson() => _$SelectProposedTimeRequestToJson(this);
}
