import 'package:flutter/material.dart';

class CheckboxList extends StatefulWidget {
  final Map<String, bool> initialKeywords;
  final Function(List<String>) onSelectedKeywordsChange;

  CheckboxList({
    required this.initialKeywords,
    required this.onSelectedKeywordsChange,
  });

  @override
  _CheckboxListState createState() => _CheckboxListState();
}

class _CheckboxListState extends State<CheckboxList> {
  late Map<String, bool> keywordList;

  @override
  void initState() {
    super.initState();
    keywordList = widget.initialKeywords;
  }

  void handleCheckboxChanged(String key, bool? value) {
    setState(() {
      keywordList[key] = value!;
    });
    print(keywordList);
    widget.onSelectedKeywordsChange(
      keywordList.entries.where((e) => e.value).map((e) => e.key).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: keywordList.keys.map(
        (String key) {
          return CheckboxListTile(
            title: Text(key),
            value: keywordList[key],
            onChanged: (value) => handleCheckboxChanged(key, value),
          );
        },
      ).toList(),
    );
  }
}
