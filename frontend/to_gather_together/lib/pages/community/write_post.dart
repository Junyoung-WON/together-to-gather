import 'package:flutter/material.dart';
import 'package:to_gather_together/http/community_req.dart';

class WritePostPage extends StatefulWidget {
  const WritePostPage({super.key});

  @override
  State<WritePostPage> createState() => _WritePostPageState();
}

class _WritePostPageState extends State<WritePostPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _postController = TextEditingController();
  // FocusNode focusNode = FocusNode();

  @override
  void dispose() {
    _titleController.dispose();
    _postController.dispose();
    // focusNode.dispose();
    super.dispose();
  }

  // 포커스를 해제하고 키보드를 숨기는 메소드
  void _unfocus(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _unfocus(context);
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          foregroundColor: Colors.black,
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text('글쓰기'),
          actions: <Widget>[
            TextButton(
              child: Text(
                '완료',
                style: TextStyle(color: Colors.black),
              ),
              onPressed: () async {
                String title = _titleController.text;
                String content = _postController.text;
                print("$title, $content");
                var response = await uploadPost(title, content);
                if (response['check'] == "success") {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('게시물 등록이 완료되었습니다.'),
                    duration: Duration(seconds: 4),
                  ));
                  Navigator.pop(context);
                }
                else if(response['check'] == "error") {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('게시물 등록에 실패했습니다.\n잠시 후 다시 시도해주세요.'),
                    duration: Duration(seconds: 4),
                  ));
                }
                else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('에러가 발생했습니다.\n잠시 후 다시 시도해주세요.'),
                    duration: Duration(seconds: 4),
                  ));
                }
              },
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: '제목',
                  border: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.black),
                  ),
                ),
                maxLength: 50,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Center(
                child: TextField(
                  controller: _postController,
                  decoration: InputDecoration(
                    hintText: '내용을 여기에 입력하세요.',
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                  ),
                  maxLength: 500,
                  maxLines: null, // Set null to allow expandable input box
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
