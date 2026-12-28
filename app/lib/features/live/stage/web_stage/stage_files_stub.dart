import 'stage_files.dart';

/// Only the web app keeps files, see stage_files_web.dart.
StageFileSource openStageFileSource() => throw UnsupportedError('web-only');
