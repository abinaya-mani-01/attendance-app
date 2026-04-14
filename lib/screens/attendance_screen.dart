import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/subject.dart';
import '../models/student.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
class AttendanceScreen extends StatefulWidget {
  final Subject subject;

  const AttendanceScreen({Key? key, required this.subject}) : super(key: key);

  @override
  _AttendanceScreenState createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final ApiService _apiService = ApiService();
  List<Student> _students = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String _currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
  List<String> _markedDates = [];

  bool get _isScheduledDay {
    DateTime date = DateFormat('yyyy-MM-dd').parse(_currentDate);
    // If schedule days empty, assume it's valid to avoid locking out accidentally
    if (widget.subject.scheduleDays.isEmpty) return true;
    return widget.subject.scheduleDays.contains(date.weekday);
  }

  @override
  void initState() {
    super.initState();
    _loadStudents();
    _loadMarkedDates();
  }

  void _loadMarkedDates() async {
    final dates = await _apiService.getMarkedDates(widget.subject.id);
    if (mounted) {
      setState(() {
        _markedDates = dates;
      });
    }
  }

  void _loadStudents() async {
    final students = await _apiService.getStudents(widget.subject.id);
    setState(() {
      _students = students;
      _isLoading = false;
    });
  }

  void _submitAttendance() async {
    if (_students.isEmpty) return;

    setState(() {
      _isSaving = true;
    });

    final success = await _apiService.submitAttendance(
      widget.subject.id,
      _currentDate,
      _students,
    );

    setState(() {
      _isSaving = false;
    });

    if (success) {
      setState(() {
        if (!_markedDates.contains(_currentDate)) {
          _markedDates.add(_currentDate);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Attendance saved successfully for $_currentDate')),
      );
      Navigator.pop(context); // Go back to dashboard on success
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save attendance. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Attendance: ${widget.subject.name}'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Date: $_currentDate',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton(
                  onPressed: _showDatePicker,
                  child: Text('Change Date'),
                ),
              ],
            ),
          ),
          Expanded(
            child: !_isScheduledDay
                ? Center(
                    child: Text(
                      'No schedule today',
                      style: TextStyle(fontSize: 18, color: Colors.redAccent),
                    ),
                  )
                : _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : _students.isEmpty
                        ? Center(child: Text('No students found for this subject.'))
                        : ListView.builder(
                        itemCount: _students.length,
                        itemBuilder: (context, index) {
                          final student = _students[index];
                          return Card(
                            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            child: CheckboxListTile(
                              title: Text(student.name),
                              subtitle: Text('ID: ${student.id}'),
                              value: student.isPresent,
                              activeColor: Colors.green,
                              checkColor: Colors.white,
                              onChanged: (bool? value) {
                                setState(() {
                                  student.isPresent = value ?? false;
                                });
                              },
                              secondary: CircleAvatar(
                                backgroundColor: student.isPresent ? Colors.green : Colors.red,
                                child: Text(
                                  student.isPresent ? 'P' : 'A',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: (_students.isNotEmpty && _isScheduledDay)
          ? FloatingActionButton.extended(
              onPressed: _isSaving ? null : _submitAttendance,
              label: _isSaving ? Text('Saving...') : Text('Submit Attendance'),
              icon: _isSaving ? SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Icon(Icons.save),
            )
          : null,
    );
  }

  void _showDatePicker() async {
    final pickedDate = await showDialog<DateTime>(
      context: context,
      builder: (context) => _CustomDatePickerDialog(
        markedDates: _markedDates,
        scheduleDays: widget.subject.scheduleDays,
        initialDate: DateFormat('yyyy-MM-dd').parse(_currentDate),
      ),
    );

    if (pickedDate != null) {
      setState(() {
        _currentDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }
}

class _CustomDatePickerDialog extends StatefulWidget {
  final List<String> markedDates;
  final List<int> scheduleDays;
  final DateTime initialDate;

  const _CustomDatePickerDialog({
    Key? key,
    required this.markedDates,
    required this.scheduleDays,
    required this.initialDate,
  }) : super(key: key);

  @override
  __CustomDatePickerDialogState createState() => __CustomDatePickerDialogState();
}

class __CustomDatePickerDialogState extends State<_CustomDatePickerDialog> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.initialDate;
    _selectedDay = widget.initialDate;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              Navigator.pop(context, selectedDay);
            },
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) {
                return _buildDayCell(day);
              },
              todayBuilder: (context, day, focusedDay) {
                return _buildDayCell(day, isToday: true);
              },
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          )
        ],
      ),
    );
  }

  Widget _buildDayCell(DateTime day, {bool isToday = false}) {
    String dateStr = DateFormat('yyyy-MM-dd').format(day);
    bool isMarked = widget.markedDates.contains(dateStr);

    // Check if it's a scheduled day
    bool isScheduled = widget.scheduleDays.isEmpty || widget.scheduleDays.contains(day.weekday);

    DateTime now = DateTime.now();
    DateTime todayDate = DateTime(now.year, now.month, now.day);
    DateTime dayDate = DateTime(day.year, day.month, day.day);
    bool isPastOrToday = dayDate.isBefore(todayDate) || dayDate.isAtSameMomentAs(todayDate);

    Color? bgColor;
    if (isMarked) {
      bgColor = Colors.green;
    } else if (isPastOrToday && isScheduled) {
      bgColor = Colors.redAccent;
    }

    return Container(
      margin: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: isToday ? Border.all(color: Colors.blue, width: 2) : null,
      ),
      alignment: Alignment.center,
      child: Text(
        '${day.day}',
        style: TextStyle(
          color: bgColor != null ? Colors.white : Colors.black,
        ),
      ),
    );
  }
}
