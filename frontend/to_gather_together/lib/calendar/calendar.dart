import 'dart:async';
import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:to_gather_together/calendar/add_photo.dart';
import 'package:to_gather_together/http/http.dart';

class PhotoCalendar extends StatefulWidget {
  @override
  _PhotoCalendarState createState() => _PhotoCalendarState();
}

class _PhotoCalendarState extends State<PhotoCalendar> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  Map<DateTime, List> _events = {};

  @override
  void initState() {
    super.initState();
    _fetchCalendarEvents();
  }

  void _fetchCalendarEvents() async {
    var calendarEvents =
        await viewCalendarList(); // Use the HTTP request method
    if (calendarEvents != null) {
      setState(() {
        _events = _parseEvents(calendarEvents);
        print(calendarEvents);
        print("good");
      });
    }
  }

  Map<DateTime, List<Widget>> _parseEvents(dynamic calendarEvents) {
    Map<DateTime, List<Widget>> eventMap = {};
    for (var dateList in calendarEvents['dates']) {
      if (dateList.isNotEmpty) {
        String dateString = dateList.first;
        // If the server returns dates in UTC, ensure you're parsing them as UTC.
        DateTime dateUtc = DateTime.parse(dateString).toUtc();
        DateTime dateWithoutTime =
            DateTime.utc(dateUtc.year, dateUtc.month, dateUtc.day);

        // Use the date without time to avoid issues with timezones and daylight saving time
        eventMap[dateWithoutTime] = [Icon(Icons.pets)];
      }
    }
    print("Event Map: $eventMap");
    return eventMap;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('펫 캘린더'),
      ),
      body: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          Expanded(
            // This will allow the calendar to expand to fill available space
            child: TableCalendar(
              locale: 'ko_KR',
              firstDay: DateTime.utc(2010, 10, 16),
              lastDay: DateTime.utc(2030, 3, 14),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              eventLoader: (day) {
                // Convert the focused day to UTC for comparison
                DateTime dayUtc = DateTime.utc(day.year, day.month, day.day);
                final eventsForDay = _events[dayUtc] ?? [];
                print("Events for day $dayUtc: $eventsForDay");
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
                  // events는 Icon 객체의 리스트입니다.
                  if (events.isNotEmpty) {
                    print("goood?");
                    final eventWidgets = events as List<Widget>;
                    return Positioned(
                      right: 1,
                      bottom: 1,
                      child: eventWidgets.first, // 첫 번째 아이콘을 표시합니다.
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
          // ... other widgets if you have them
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          // Navigate to the AddPhotoPage when the button is pressed
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddPhotoPage(selectedDay: _selectedDay),
            ),
          );
        },
      ),
    );
  }
}
