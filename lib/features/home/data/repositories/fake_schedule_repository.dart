import '../../../../core/testing/fake_failure_switch.dart';
import '../models/schedule_item.dart';
import 'schedule_repository.dart';

/// The nursery's routine as seeded in the admin app, so both apps show the same
/// day when running offline.
class FakeScheduleRepository implements ScheduleRepository {
  FakeScheduleRepository({
    required this.failureSwitch,
    this.latency = const Duration(milliseconds: 250),
  });

  final FakeFailureSwitch failureSwitch;
  final Duration latency;

  @override
  Future<List<ScheduleItem>> fetchSchedule() async {
    await Future<void>.delayed(latency);
    failureSwitch.maybeThrow();
    return const [
      ScheduleItem(
        id: '1',
        startMinutes: 6 * 60 + 30,
        endMinutes: 9 * 60,
        title: 'Greeting the kids (Free play)',
        description: 'Settling in and choosing an activity.',
        iconKey: 'circle',
      ),
      ScheduleItem(
        id: '2',
        startMinutes: 9 * 60,
        endMinutes: 10 * 60,
        title: 'Breakfast',
        description: 'Organic sliced pears and yogurt.',
        iconKey: 'breakfast',
      ),
      ScheduleItem(
        id: '3',
        startMinutes: 10 * 60,
        endMinutes: 11 * 60,
        title: 'Learning time (ABC, 123, Colors)',
        description: 'Letters, numbers and colour recognition.',
        iconKey: 'learning',
      ),
      ScheduleItem(
        id: '4',
        startMinutes: 11 * 60,
        endMinutes: 13 * 60,
        title: 'Arts & Crafts',
        description: 'Painting and cutting, building fine motor control.',
        iconKey: 'arts',
      ),
      ScheduleItem(
        id: '5',
        startMinutes: 13 * 60,
        endMinutes: 14 * 60,
        title: 'Sensory play',
        description: 'Water, sand and dough exploration focused on tactile development.',
        iconKey: 'sensory',
      ),
      ScheduleItem(
        id: '6',
        startMinutes: 14 * 60,
        endMinutes: 15 * 60,
        title: 'Free play + Dancing',
        description: 'Music and movement.',
        iconKey: 'music',
      ),
      ScheduleItem(
        id: '7',
        startMinutes: 15 * 60,
        endMinutes: 16 * 60,
        title: 'Lunch + Calm time',
        description: 'A warm meal, then quiet rest.',
        iconKey: 'meal',
      ),
      ScheduleItem(
        id: '8',
        startMinutes: 16 * 60,
        endMinutes: 17 * 60,
        title: 'Puzzle / Blocks / Drawing',
        description: 'Problem solving in small groups.',
        iconKey: 'puzzle',
      ),
      ScheduleItem(
        id: '9',
        startMinutes: 17 * 60,
        endMinutes: 19 * 60,
        title: 'Free play',
        description: 'Winding down until pick-up.',
        iconKey: 'play',
      ),
    ];
  }
}
