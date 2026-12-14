import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/common/models/pagination_model.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';

class TripModel {
  int? totalSize;
  int? limit;
  int? offset;
  List<TripDetailsModel>? trips;

  TripModel({this.totalSize, this.limit, this.offset, this.trips});

  TripModel.fromJson(Map<String, dynamic> json) {
    // Paging arrives flat on the legacy format and nested under `pagination`
    // now. Property names are unchanged, so no caller needs an edit.
    final PaginationModel pg = PaginationModel.fromJson(json);
    totalSize = pg.totalSize;
    limit = pg.limit;
    offset = pg.offset;
    // The list moved to `data` in the new API format. `listOf` checks the legacy
    // key first, so a backend still answering with `trips` parses exactly as before
    // and only the new shape is newly understood.
    final List<dynamic>? tripEntries = ResponseParser.listOf(json, legacyKey: 'trips');
    if (tripEntries != null) {
      trips = <TripDetailsModel>[];
      for (final dynamic v in tripEntries) {
        trips!.add(TripDetailsModel.fromJson(v));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_size'] = totalSize;
    data['limit'] = limit;
    data['offset'] = offset;
    if (trips != null) {
      data['trips'] = trips!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}