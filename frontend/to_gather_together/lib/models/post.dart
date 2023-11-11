class Post {
  int postId;
  String title;
  String writer;
  String content;
  String timeStamp;
  String userId;
  int likes;

  Post({
    this.postId = 0, 
    this.title = "", 
    this.writer = "", 
    this.content = "", 
    this.timeStamp = "",
    this.userId = "", 
    this.likes = 0});

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
        postId: json['post_id'],
        title: json['title'],
        writer: json['nickname'],
        content: json['content'],
        timeStamp: json['timeStamp'],
        userId: json['user_id'],
        likes: json['likes']);
  }
}
