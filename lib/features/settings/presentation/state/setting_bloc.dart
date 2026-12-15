import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:vehicle_repair_service/features/settings/domain/entities/setting_entity/setting_entity.dart';

import 'package:vehicle_repair_service/features/settings/data/repositories/setting_repository.dart';
import 'package:vehicle_repair_service/shared/widgets/storage.dart';

export 'package:vehicle_repair_service/features/settings/domain/entities/setting_entity/setting_entity.dart'
    show SettingStatus;

part 'setting_event.dart';

part 'setting_state.dart';

class SettingBloc extends Bloc<SettingEvent, SettingState> {
  final BaseSettingRepo repository;

  SettingBloc(this.repository) : super(SettingState.initial()) {
    on<FetchSetting>(_fetchSetting);
  }

  Future<void> _fetchSetting(
    FetchSetting event,
    Emitter<SettingState> emit,
  ) async {
    emit(state.copyWith(status: SettingStatus.loading));
    String? id = await Storage.instance.getUID();
    String? token = await Storage.instance.getToken();
    Map<String, dynamic> body = {'id': id};
    final result = await repository.fetchSetting(
      url: '${dotenv.env['BASE_URL']}${dotenv.env['FETCH_SETTING']}',
      header: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: body,
    );
    result.fold(
      (l) => emit(state.copyWith(status: l.status, msg: l.msg)),
      (r) =>
          emit(state.copyWith(status: r.status, msg: r.msg, result: r.result)),
    );
  }
}
