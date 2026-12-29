import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:zeina/_core/_core.dart';
import 'package:zeina/models/models.dart';

/// What can be reported or blocked. Blocking a review blocks its writer.
enum SafetyTarget { review, seller }

class BlockedItem {
  const BlockedItem({required this.id, required this.isSeller, required this.name});

  factory BlockedItem.fromMap(Map<String, dynamic> map) => BlockedItem(
        id: intFromAny(map['id']),
        isSeller: map['type'] == 'seller',
        name: map['name']?.toString() ?? '',
      );

  final int id;
  final bool isSeller;
  final String name;
}

final safetyRepoProvider = Provider<SafetyRepo>((ref) => SafetyRepo(ref));

final blockedListProvider = FutureProvider.autoDispose<List<BlockedItem>>((ref) async {
  final res = await ref.watch(safetyRepoProvider).blocks();
  return res.fold((l) => Future.error(l.message, l.stackTrace), (r) => r.data);
});

/// Report and block (App Store guideline 1.2).
class SafetyRepo {
  SafetyRepo(this._ref);

  final Ref _ref;
  DioClient get _dio => DioClient(_ref);

  FutureEither<ApiResponse<PostMessage>> report(SafetyTarget target, int id, String reason, String details) =>
      _post(Endpoints.report, {'type': target.name, 'id': id, 'reason': reason, 'details': details});

  FutureEither<ApiResponse<PostMessage>> block(SafetyTarget target, int id) =>
      _post(Endpoints.block, {'type': target.name, 'id': id});

  FutureEither<ApiResponse<PostMessage>> unblock(int blockId) => _post(Endpoints.unblock, {'id': blockId});

  FutureEither<ApiResponse<PostMessage>> unblockSeller(int sellerId) =>
      _post(Endpoints.unblock, {'seller_id': sellerId});

  FutureEither<ApiResponse<List<BlockedItem>>> blocks() async {
    try {
      final response = await _dio.get(Endpoints.blocks);
      return right(
        ApiResponse.fromMap(
          response.data,
          (map) => List<BlockedItem>.from(map['blocks'].map((x) => BlockedItem.fromMap(x))),
        ),
      );
    } on DioException catch (e, s) {
      return left(DioExp(e).toFailure(s));
    }
  }

  FutureEither<ApiResponse<PostMessage>> _post(String url, Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(url, data: data);
      return right(ApiResponse.fromMap(response.data, (map) => PostMessage.fromMap(map)));
    } on DioException catch (e) {
      return left(DioExp(e).toFailure());
    }
  }
}
