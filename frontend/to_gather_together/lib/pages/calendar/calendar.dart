import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:to_gather_together/pages/calendar/add_photo.dart';
import 'package:to_gather_together/http/http.dart';

class PhotoCalendar extends StatefulWidget {
  const PhotoCalendar({super.key});

  @override
  State<PhotoCalendar> createState() => _PhotoCalendarState();
}

class _PhotoCalendarState extends State<PhotoCalendar> {
  final CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  Map<DateTime, List> _events = {};

  @override
  void initState() {
    super.initState();
    _fetchCalendarEvents();
  }

  void _fetchCalendarEvents() async {
    var calendarEvents = await viewCalendarList(); // HTTP 요청 메소드 사용
    if (calendarEvents != null) {
      setState(() {
        _events = _parseEvents(calendarEvents);
      });
    }
  }

  Map<DateTime, List<Widget>> _parseEvents(dynamic calendarEvents) {
    Map<DateTime, List<Widget>> eventMap = {};
    for (var dateList in calendarEvents['dates']) {
      if (dateList.isNotEmpty) {
        String dateString = dateList.first;
        DateTime dateUtc = DateTime.parse(dateString).toUtc();
        // 날짜에 하루를 더합니다.
        DateTime dateWithAddedDay = dateUtc.add(Duration(days: 1));
        DateTime dateWithoutTime = DateTime.utc(dateWithAddedDay.year,
            dateWithAddedDay.month, dateWithAddedDay.day);

        eventMap[dateWithoutTime] = [Icon(Icons.pets)];
      }
    }
    return eventMap;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('펫 캘린더'),
        automaticallyImplyLeading: false,
        centerTitle: true,
      ),
      body: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          Expanded(
            child: TableCalendar(
              locale: 'ko_KR',
              firstDay: DateTime.utc(2010, 10, 16),
              lastDay: DateTime.utc(2030, 3, 14),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) async {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                String formattedDate =
                    DateFormat('yyyy-MM-dd').format(selectedDay.toUtc());
                if (_events.containsKey(selectedDay)) {
                  var detailData = await viewDetailCalendar(formattedDate);
                  if (detailData != null) {
                    _showDetailDialog(detailData);
                  }
                }
              },
              eventLoader: (day) {
                DateTime dayUtc = DateTime.utc(day.year, day.month, day.day);
                final eventsForDay = _events[dayUtc] ?? [];
                return eventsForDay;
              },
              calendarStyle: CalendarStyle(
                markerDecoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
              ),
              calendarBuilders: CalendarBuilders(
                markerBuilder: (context, date, events) {
                  if (events.isNotEmpty) {
                    final eventWidgets = events as List<Widget>;
                    return Positioned(
                      right: 1,
                      bottom: 1,
                      child: eventWidgets.first,
                    );
                  }
                },
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible:
                    false, // This hides the button that changes the calendar format
              ),
            ),
          ),
          // ... 다른 위젯들이 있다면 여기에 추가
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        backgroundColor: Colors.orange,
        onPressed: () {
          // AddPhotoPage로 이동할 때 선택한 날짜를 전달
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddPhotoPage(selectedDay: _selectedDay),
            ),
          );
        },
      ),
    );
  }

  void _showDetailDialog(dynamic detailData) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('추억 일기'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Image.memory(base64Decode(detailData['image'])),
                SizedBox(height: 10),
                Text(detailData['content']),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('닫기'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
