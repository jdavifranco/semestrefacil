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

  static String m5(color) =>
      "${Intl.select(color, {'green': 'Green', 'blue': 'Blue', 'red': 'Red', 'purple': 'Purple', 'amber': 'Amber', 'other': 'Teal'})}";

  static String m6(count) =>
      "${Intl.plural(count, zero: 'The course will leave your list. This can\'t be undone.', one: 'The course and its activity will leave your list. This can\'t be undone.', other: 'The course and its ${count} activities will leave your list. This can\'t be undone.')}";

  static String m7(count) =>
      "${Intl.plural(count, one: 'Its photo will be deleted too.', other: 'Its ${count} photos will be deleted too.')}";

  static String m8(name) => "Delete ${name}?";

  static String m9(name) => "Options for ${name}";

  static String m10(index, count, day) => "Photo ${index} of ${count}, ${day}";

  static String m11(count) =>
      "${Intl.plural(count, one: 'Photo saved.', other: '${count} photos saved.')}";

  static String m12(count) =>
      "${Intl.plural(count, one: 'One photo has no date of its own, so it was filed under today. Open it to change that.', other: '${count} photos have no date of their own, so they were filed under today. Open each one to change that.')}";

  static String m13(count) =>
      "${Intl.plural(count, zero: 'Photos', one: '${count} photo', other: '${count} photos')}";

  static String m14(name) => "${name} photos";

  static String m15(first, last) => "${first} to ${last}";

  static String m16(count) => "${count} days before";

  static String m17(title, date, time) =>
      "Next reminder: ${title}, ${date}, at ${time}. Android may delay it by up to an hour.";

  static String m18(time) =>
      "The app reminds you a week before and the day before, at ${time}. You can change this later.";

  static String m19(title) => "Fix ${title}";

  static String m20(title) => "Include ${title}";

  static String m21(dates) =>
      "The syllabus also mentions ${dates}. Check which one holds.";

  static String m22(count) =>
      "${Intl.plural(count, zero: 'Select an activity', one: 'Save ${count} activity', other: 'Save ${count} activities')}";

  static String m23(count, discipline) =>
      "${Intl.plural(count, one: '${count} activity saved to ${discipline}.', other: '${count} activities saved to ${discipline}.')}";

  static String m24(selected, total) => "Selected: ${selected} of ${total}";

  static String m25(count) =>
      "${Intl.plural(count, zero: 'No dates found', one: '${count} date found', other: '${count} dates found')}";

  static String m26(percent) => "Reading the syllabus… ${percent}%";

  static String m27(count, name) =>
      "${Intl.plural(count, one: '${count} date to check', other: '${count} dates to check')} in ${name}";

  static String m28(name) => "Remove ${name}";

  static String m29(count) =>
      "${Intl.plural(count, zero: 'No activities saved', one: '${count} activity saved', other: '${count} activities saved')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "activitiesAdd": MessageLookupByLibrary.simpleMessage("New activity"),
    "activitiesAddSyllabus": MessageLookupByLibrary.simpleMessage(
      "Add a syllabus",
    ),
    "activitiesAllDisciplines": MessageLookupByLibrary.simpleMessage(
      "All courses",
    ),
    "activitiesCollapse": MessageLookupByLibrary.simpleMessage(
      "Hide activities",
    ),
    "activitiesCount": m0,
    "activitiesExpand": MessageLookupByLibrary.simpleMessage("Show activities"),
    "activitiesFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "activitiesFilterDiscipline": MessageLookupByLibrary.simpleMessage(
      "Filter by course",
    ),
    "activitiesFilterExams": MessageLookupByLibrary.simpleMessage("Exams"),
    "activitiesFilterTasks": MessageLookupByLibrary.simpleMessage(
      "Assignments and others",
    ),
    "activitiesNextDays": MessageLookupByLibrary.simpleMessage("Next 7 days"),
    "activitiesNextUp": MessageLookupByLibrary.simpleMessage("Next up"),
    "activitiesNoExams": MessageLookupByLibrary.simpleMessage("No exams yet."),
    "activitiesNoTasks": MessageLookupByLibrary.simpleMessage(
      "Nothing besides exams yet.",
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
    "activityFormNoDisciplines": MessageLookupByLibrary.simpleMessage(
      "Create a course first",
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
    "activityTypeOther": MessageLookupByLibrary.simpleMessage("Other"),
    "activityTypePresentation": MessageLookupByLibrary.simpleMessage(
      "Presentation",
    ),
    "activityTypeSeminar": MessageLookupByLibrary.simpleMessage("Seminar"),
    "appTitle": MessageLookupByLibrary.simpleMessage("SemestreFácil"),
    "calendarBackToToday": MessageLookupByLibrary.simpleMessage(
      "Back to today",
    ),
    "calendarEmptyDay": MessageLookupByLibrary.simpleMessage(
      "Nothing due on this day.",
    ),
    "calendarEmptyMonth": MessageLookupByLibrary.simpleMessage(
      "Nothing due in this month.",
    ),
    "calendarNextMonth": MessageLookupByLibrary.simpleMessage("Next month"),
    "calendarPreviousMonth": MessageLookupByLibrary.simpleMessage(
      "Previous month",
    ),
    "calendarTitle": MessageLookupByLibrary.simpleMessage("Calendar"),
    "calendarWholeMonth": MessageLookupByLibrary.simpleMessage("Whole month"),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "disciplineColor": MessageLookupByLibrary.simpleMessage("Color"),
    "disciplineColorName": m5,
    "disciplineCreate": MessageLookupByLibrary.simpleMessage("Create course"),
    "disciplineCreated": MessageLookupByLibrary.simpleMessage(
      "Course created.",
    ),
    "disciplineDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "disciplineDeleteMessage": m6,
    "disciplineDeletePhotos": m7,
    "disciplineDeleteTitle": m8,
    "disciplineDeleted": MessageLookupByLibrary.simpleMessage(
      "Course deleted.",
    ),
    "disciplineEdit": MessageLookupByLibrary.simpleMessage("Edit"),
    "disciplineName": MessageLookupByLibrary.simpleMessage("Name"),
    "disciplineNameHint": MessageLookupByLibrary.simpleMessage(
      "E.g. Calculus I",
    ),
    "disciplineNameInUse": MessageLookupByLibrary.simpleMessage(
      "You already have a course with this name.",
    ),
    "disciplineNameRequired": MessageLookupByLibrary.simpleMessage(
      "Enter the course name.",
    ),
    "disciplineOptions": m9,
    "disciplineSave": MessageLookupByLibrary.simpleMessage("Save"),
    "disciplineSaved": MessageLookupByLibrary.simpleMessage("Course saved."),
    "disciplineSheetEditTitle": MessageLookupByLibrary.simpleMessage(
      "Edit course",
    ),
    "disciplinesAdd": MessageLookupByLibrary.simpleMessage("New course"),
    "disciplinesAddFromSyllabus": MessageLookupByLibrary.simpleMessage(
      "Import the syllabus (PDF)",
    ),
    "disciplinesAddFromSyllabusHint": MessageLookupByLibrary.simpleMessage(
      "The course is created along with the dates of its exams and assignments.",
    ),
    "disciplinesAddManually": MessageLookupByLibrary.simpleMessage(
      "Create without a syllabus",
    ),
    "disciplinesAddManuallyHint": MessageLookupByLibrary.simpleMessage(
      "Just a name and a color. You add the activities later.",
    ),
    "disciplinesEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Create this semester\'s courses here, or add a syllabus: its course is created along with the dates.",
    ),
    "disciplinesEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No courses yet",
    ),
    "disciplinesTitle": MessageLookupByLibrary.simpleMessage("Courses"),
    "photoChangeDate": MessageLookupByLibrary.simpleMessage("Change date"),
    "photoDateChanged": MessageLookupByLibrary.simpleMessage("Date changed."),
    "photoDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "photoDeleteMessage": MessageLookupByLibrary.simpleMessage(
      "It will leave the app. This cannot be undone.",
    ),
    "photoDeleteTitle": MessageLookupByLibrary.simpleMessage(
      "Delete this photo?",
    ),
    "photoDeleted": MessageLookupByLibrary.simpleMessage("Photo deleted."),
    "photoLabel": m10,
    "photoMissing": MessageLookupByLibrary.simpleMessage(
      "The file of this photo is no longer on the phone.",
    ),
    "photosAdded": m11,
    "photosAddedUndated": m12,
    "photosCount": m13,
    "photosEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "Keep the photos of the board and the handouts here. They are sorted by date.",
    ),
    "photosEmptyTitle": MessageLookupByLibrary.simpleMessage("No photos yet"),
    "photosFilterAll": MessageLookupByLibrary.simpleMessage("All"),
    "photosFilterDay": MessageLookupByLibrary.simpleMessage("One day"),
    "photosFilterDayHint": MessageLookupByLibrary.simpleMessage(
      "Show the photos of one day",
    ),
    "photosFilterPeriod": MessageLookupByLibrary.simpleMessage("A period"),
    "photosFilterPeriodHint": MessageLookupByLibrary.simpleMessage(
      "Show the photos of a period",
    ),
    "photosNoneInPeriod": MessageLookupByLibrary.simpleMessage(
      "No photos in this period.",
    ),
    "photosOfDiscipline": m14,
    "photosPeriod": m15,
    "photosPick": MessageLookupByLibrary.simpleMessage("Gallery"),
    "photosTake": MessageLookupByLibrary.simpleMessage("Take photo"),
    "photosTitle": MessageLookupByLibrary.simpleMessage("Photos"),
    "remindersBlockedMessage": MessageLookupByLibrary.simpleMessage(
      "SemestreFácil\'s notifications are turned off on your phone. Without them, no reminder arrives.",
    ),
    "remindersBlockedTitle": MessageLookupByLibrary.simpleMessage(
      "Reminders are blocked",
    ),
    "remindersFailed": MessageLookupByLibrary.simpleMessage(
      "The reminders couldn\'t be scheduled. Close the app and open it again.",
    ),
    "remindersLeadDayBefore": MessageLookupByLibrary.simpleMessage(
      "The day before",
    ),
    "remindersLeadDays": m16,
    "remindersLeadSameDay": MessageLookupByLibrary.simpleMessage("On the day"),
    "remindersLeadWeek": MessageLookupByLibrary.simpleMessage("A week before"),
    "remindersNext": m17,
    "remindersNone": MessageLookupByLibrary.simpleMessage(
      "No reminders ahead. They are created on their own when you add activities.",
    ),
    "remindersNotNow": MessageLookupByLibrary.simpleMessage("Not now"),
    "remindersOfferMessage": m18,
    "remindersOfferTitle": MessageLookupByLibrary.simpleMessage(
      "Want reminders for exams and due dates?",
    ),
    "remindersOpenSettings": MessageLookupByLibrary.simpleMessage(
      "Open settings",
    ),
    "remindersSwitch": MessageLookupByLibrary.simpleMessage("Get reminders"),
    "remindersSwitchHint": MessageLookupByLibrary.simpleMessage(
      "Notifications before exams, assignments and other activities.",
    ),
    "remindersTime": MessageLookupByLibrary.simpleMessage("Time"),
    "remindersTitle": MessageLookupByLibrary.simpleMessage("Reminders"),
    "remindersTurnOn": MessageLookupByLibrary.simpleMessage(
      "Turn on reminders",
    ),
    "remindersWhen": MessageLookupByLibrary.simpleMessage("When to remind"),
    "reviewDiscipline": MessageLookupByLibrary.simpleMessage("Course"),
    "reviewDisciplineExisting": MessageLookupByLibrary.simpleMessage(
      "You already have this course. The activities will go into it.",
    ),
    "reviewDisciplineRequired": MessageLookupByLibrary.simpleMessage(
      "Enter the course.",
    ),
    "reviewEdit": m19,
    "reviewEditDone": MessageLookupByLibrary.simpleMessage("Done"),
    "reviewEditTitle": MessageLookupByLibrary.simpleMessage("Fix activity"),
    "reviewInclude": m20,
    "reviewIntro": MessageLookupByLibrary.simpleMessage(
      "Check them against the syllabus. Untick what you don\'t want to save and tap an activity to fix it.",
    ),
    "reviewOtherDates": m21,
    "reviewSave": m22,
    "reviewSaved": m23,
    "reviewSelectedCount": m24,
    "reviewTitle": MessageLookupByLibrary.simpleMessage("Review dates"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage(
      "Something went wrong. Try again.",
    ),
    "syllabusDatesFound": m25,
    "syllabusFailed": MessageLookupByLibrary.simpleMessage(
      "This PDF couldn\'t be read.",
    ),
    "syllabusNoDatesHint": MessageLookupByLibrary.simpleMessage(
      "If the PDF is a photo or a scan, add the dates by hand.",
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
    "syllabusReading": m26,
    "syllabusReadyToReview": m27,
    "syllabusRemove": m28,
    "syllabusReview": MessageLookupByLibrary.simpleMessage("Review and save"),
    "syllabusSaved": m29,
    "syllabusSeeActivities": MessageLookupByLibrary.simpleMessage(
      "See activities",
    ),
    "syllabusTitle": MessageLookupByLibrary.simpleMessage("Syllabi"),
    "syllabusWaiting": MessageLookupByLibrary.simpleMessage(
      "Reading, please wait…",
    ),
    "tryAgain": MessageLookupByLibrary.simpleMessage("Try again"),
    "welcomeMessage": MessageLookupByLibrary.simpleMessage(
      "Add your syllabi and keep track of the exams and assignments of each course.",
    ),
    "welcomeTitle": MessageLookupByLibrary.simpleMessage(
      "Your semester in one place",
    ),
  };
}
