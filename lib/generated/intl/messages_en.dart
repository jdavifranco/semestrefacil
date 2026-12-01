// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(count) =>
      "${Intl.plural(count, zero: 'No activities', one: '${count} activity', other: '${count} activities')}";

  static String m1(count) =>
      "${Intl.plural(count, zero: 'Nothing ahead', one: '${count} ahead', other: '${count} ahead')}";

  static String m2(title) =>
      "“${title}” will leave your list. This can\'t be undone.";

  static String m3(count) => "In ${count} days";

  static String m4(title) => "Options for ${title}";

  static String m5(count) =>
      "${Intl.plural(count, zero: 'No dates found', one: '${count} date found', other: '${count} dates found')}";

  static String m6(percent) => "Reading the syllabus… ${percent}%";

  static String m7(name) => "Remove ${name}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "activitiesAdd": MessageLookupByLibrary.simpleMessage("New activity"),
    "activitiesAddSyllabus": MessageLookupByLibrary.simpleMessage(
      "Add a syllabus",
    ),
    "activitiesCollapse": MessageLookupByLibrary.simpleMessage(
      "Hide activities",
    ),
    "activitiesCount": m0,
    "activitiesEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Add a course\'s syllabus to see its exams and assignments here.",
    ),
    "activitiesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No activities yet",
    ),
    "activitiesExpand": MessageLookupByLibrary.simpleMessage("Show activities"),
    "activitiesFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "activitiesFilterExams": MessageLookupByLibrary.simpleMessage("Exams"),
    "activitiesFilterTasks": MessageLookupByLibrary.simpleMessage(
      "Assignments and lists",
    ),
    "activitiesNextDays": MessageLookupByLibrary.simpleMessage("Next 7 days"),
    "activitiesNextUp": MessageLookupByLibrary.simpleMessage("Next up"),
    "activitiesNoExams": MessageLookupByLibrary.simpleMessage("No exams yet."),
    "activitiesNoTasks": MessageLookupByLibrary.simpleMessage(
      "No assignments or exercise lists yet.",
    ),
    "activitiesSectionUpcoming": m1,
    "activitiesTitle": MessageLookupByLibrary.simpleMessage("Activities"),
    "activityDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "activityDeleteMessage": m2,
    "activityDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete activity?",
    ),
    "activityDeleted": MessageLookupByLibrary.simpleMessage(
      "Activity deleted.",
    ),
    "activityEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "activityFormDate": MessageLookupByLibrary.simpleMessage("Date"),
    "activityFormDateHint": MessageLookupByLibrary.simpleMessage(
      "Choose the date",
    ),
    "activityFormDateRequired": MessageLookupByLibrary.simpleMessage(
      "Choose the date.",
    ),
    "activityFormDiscipline": MessageLookupByLibrary.simpleMessage("Course"),
    "activityFormDisciplineHint": MessageLookupByLibrary.simpleMessage(
      "Choose the course",
    ),
    "activityFormDisciplineRequired": MessageLookupByLibrary.simpleMessage(
      "Choose the course.",
    ),
    "activityFormEditTitle": MessageLookupByLibrary.simpleMessage(
      "Edit activity",
    ),
    "activityFormName": MessageLookupByLibrary.simpleMessage("Title"),
    "activityFormNameHint": MessageLookupByLibrary.simpleMessage(
      "E.g. Exam 1: limits and derivatives",
    ),
    "activityFormNameRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a title.",
    ),
    "activityFormNewTitle": MessageLookupByLibrary.simpleMessage(
      "New activity",
    ),
    "activityFormSave": MessageLookupByLibrary.simpleMessage("Save"),
    "activityFormType": MessageLookupByLibrary.simpleMessage("Type"),
    "activityInDays": m3,
    "activityOptions": m4,
    "activityPast": MessageLookupByLibrary.simpleMessage("Past"),
    "activitySaved": MessageLookupByLibrary.simpleMessage("Activity saved."),
    "activityToday": MessageLookupByLibrary.simpleMessage("Today"),
    "activityTomorrow": MessageLookupByLibrary.simpleMessage("Tomorrow"),
    "activityTypeAssignment": MessageLookupByLibrary.simpleMessage(
      "Assignment",
    ),
    "activityTypeExam": MessageLookupByLibrary.simpleMessage("Exam"),
    "activityTypeExerciseList": MessageLookupByLibrary.simpleMessage(
      "Exercise list",
    ),
    "appTitle": MessageLookupByLibrary.simpleMessage("SemestreFácil"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "homeAddSyllabus": MessageLookupByLibrary.simpleMessage("Add a syllabus"),
    "homeMessage": MessageLookupByLibrary.simpleMessage(
      "Add your syllabi and keep track of the exams and assignments of each course.",
    ),
    "homeSeeActivities": MessageLookupByLibrary.simpleMessage("See activities"),
    "homeTitle": MessageLookupByLibrary.simpleMessage(
      "Your semester in one place",
    ),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Try again.",
    ),
    "syllabusDatesFound": m5,
    "syllabusFailed": MessageLookupByLibrary.simpleMessage(
      "This PDF couldn\'t be read.",
    ),
    "syllabusOfficialNote": MessageLookupByLibrary.simpleMessage(
      "Check the dates found: the official syllabus and your professor\'s notices prevail.",
    ),
    "syllabusPick": MessageLookupByLibrary.simpleMessage("Choose PDF"),
    "syllabusPickAnother": MessageLookupByLibrary.simpleMessage(
      "Add another PDF",
    ),
    "syllabusPickMessage": MessageLookupByLibrary.simpleMessage(
      "One syllabus per course. We\'ll look for exam and assignment dates in each one.",
    ),
    "syllabusPickTitle": MessageLookupByLibrary.simpleMessage(
      "Add this semester\'s PDFs",
    ),
    "syllabusPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "The PDFs stay on this device only, for your personal use.",
    ),
    "syllabusReading": m6,
    "syllabusRemove": m7,
    "syllabusSeeActivities": MessageLookupByLibrary.simpleMessage(
      "See activities",
    ),
    "syllabusTitle": MessageLookupByLibrary.simpleMessage("Syllabi"),
    "syllabusWaiting": MessageLookupByLibrary.simpleMessage(
      "Reading, please wait…",
    ),
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
  };
}
