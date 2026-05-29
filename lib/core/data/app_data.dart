import '../constants/demo_subjects.dart';

class AppData {
  static final List<DemoSubject> subjects = List.from(demoSubjects);

  static void addSubject(DemoSubject subject) {
    subjects.add(subject);
  }

  static void addCardToSubject({
    required String subjectTitle,
    required DemoCard card,
  }) {
    final index = subjects.indexWhere((item) => item.title == subjectTitle);

    if (index == -1) return;

    final oldSubject = subjects[index];

    subjects[index] = DemoSubject(
      title: oldSubject.title,
      subject: oldSubject.subject,
      cards: [
        ...oldSubject.cards,
        card,
      ],
    );
  }
}
