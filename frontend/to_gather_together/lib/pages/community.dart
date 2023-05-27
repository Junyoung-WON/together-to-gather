import 'package:flutter/material.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(
                  width: 2,
                  color: Colors.black45
                  ),
                ),
            ),
            height: 80,
            child: Center(
              child: Text('커뮤니티'),
              ),
          ),
          SingleChildScrollView(
            child: ListView.builder(
              itemBuilder: (context, index) {
                
              },
            ),
          ),
        ],
      ),
    );
  }
}