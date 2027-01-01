// Package imports:
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

/// The month, arrows and view button above the planner's calendar.
///
/// It replaces the header of table_calendar, which draws its buttons with
/// Flutter's older Material library and so cannot follow the application's
/// theme.
class CalendarHeader extends StatelessWidget {
  const CalendarHeader({
    required this.focusedDay,
    required this.format,
    required this.formats,
    required this.onPrevious,
    required this.onNext,
    required this.onFormatChanged,
    super.key,
  });

  final DateTime focusedDay;
  final CalendarFormat format;

  /// The views to choose from and their names, in the order they are offered.
  final Map<CalendarFormat, String> formats;

  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<CalendarFormat> onFormatChanged;

  void _showNextFormat() {
    final all = formats.keys.toList();
    onFormatChanged(all[(all.indexOf(format) + 1) % all.length]);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous page',
            icon: const Icon(Icons.chevron_left),
            onPressed: onPrevious,
          ),
          Expanded(
            child: Text(
              DateFormat.yMMMM().format(focusedDay),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Tooltip(
            message: 'Change view',
            child: OutlinedButton(
              onPressed: _showNextFormat,
              child: Text(formats[format]!),
            ),
          ),
          IconButton(
            tooltip: 'Next page',
            icon: const Icon(Icons.chevron_right),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
