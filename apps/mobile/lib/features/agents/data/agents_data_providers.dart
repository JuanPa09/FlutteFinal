import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/repositories/agents_repository.dart';
import '../domain/repositories/file_picker_service.dart';
import 'datasources/agents_remote_data_source.dart';
import 'repositories/agents_repository_impl.dart';
import 'services/system_file_picker_service.dart';

final agentsRemoteDataSourceProvider = Provider<AgentsRemoteDataSource>(
  (ref) => AgentsRemoteDataSource(ref.watch(dioProvider)),
);

final agentsRepositoryProvider = Provider<AgentsRepository>(
  (ref) => AgentsRepositoryImpl(ref.watch(agentsRemoteDataSourceProvider)),
);

final filePickerServiceProvider = Provider<FilePickerService>(
  (ref) => SystemFilePickerService(),
);
