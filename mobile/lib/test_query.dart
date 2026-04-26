import 'package:on_audio_query/on_audio_query.dart';

void main() async {
  final q = OnAudioQuery();
  List<dynamic> videos = await q.queryWithFilters("", WithFiltersType.VIDEOS);
}
