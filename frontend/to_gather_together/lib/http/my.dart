import 'package:to_gather_together/http/set_dio.dart';

Future<List<dynamic>> getMyPageInfo() async {
  var dio = await initDio();

  var response = await dio!.get('/mypage/get_mypage');

  print('status code : ${response.statusCode}');
  var data = response.data;
  // print('response.data: $data');
  if (response.statusCode == 200) {
    return data;
  }
  return List.empty();
}
