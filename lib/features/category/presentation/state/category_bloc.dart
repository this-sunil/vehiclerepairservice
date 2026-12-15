import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:vehicle_repair_service/features/category/data/repositories/category_repository.dart';
import 'package:vehicle_repair_service/shared/widgets/storage.dart';

import 'package:vehicle_repair_service/features/category/domain/entities/cat_entity/cat_entity.dart'
    show CatStatus, Result;

export 'package:vehicle_repair_service/features/category/domain/entities/cat_entity/cat_entity.dart'
    show CatStatus, Result;

part 'category_event.dart';

part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final BaseCatRepo repository;

  CategoryBloc(this.repository) : super(CategoryState.initial()) {
    on<FetchCatEvent>(_fetchCategoryApi);
  }

  Future<void> _fetchCategoryApi(
    FetchCatEvent event,
    Emitter<CategoryState> emit,
  ) async {
    emit(state.copyWith(status: CatStatus.loading));
    log("message=>Category Service");
    String? token = await Storage.instance.getToken();
    final result = await repository.fetchCat(
      url: '${dotenv.env['BASE_URL']}${dotenv.env['FETCH_CAT_API']}',
      header: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
    );
    return result.fold(
      (l) => emit(state.copyWith(status: l.status, msg: l.msg)),
      (r) =>
          emit(state.copyWith(status: r.status, msg: r.msg, result: r.result)),
    );
  }
}
