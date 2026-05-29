class DemoCard {
  final String question;
  final String answer;

  const DemoCard({
    required this.question,
    required this.answer,
  });
}

class DemoSubject {
  final String? id;
  final String title;
  final String subject;
  final List<DemoCard> cards;

  const DemoSubject({
    this.id,
    required this.title,
    required this.subject,
    required this.cards,
  });
}

const List<DemoSubject> demoSubjects = [
  DemoSubject(
    title: 'Biology Basics',
    subject: 'Biology',
    cards: [
      DemoCard(
          question: 'What is the basic unit of life?', answer: 'The cell.'),
      DemoCard(
          question: 'What organelle produces energy?', answer: 'Mitochondria.'),
      DemoCard(
          question: 'What is photosynthesis?',
          answer: 'The process plants use to make food using sunlight.'),
      DemoCard(
          question: 'What gas do plants absorb?', answer: 'Carbon dioxide.'),
      DemoCard(question: 'What gas do plants release?', answer: 'Oxygen.'),
      DemoCard(
          question: 'What is DNA?',
          answer: 'Genetic material that carries hereditary information.'),
      DemoCard(
          question: 'What is the function of blood?',
          answer: 'To transport oxygen, nutrients, and waste.'),
      DemoCard(question: 'Which organ pumps blood?', answer: 'The heart.'),
      DemoCard(
          question: 'What do lungs do?',
          answer: 'They exchange oxygen and carbon dioxide.'),
      DemoCard(
          question: 'What is an ecosystem?',
          answer: 'A community of living organisms and their environment.'),
      DemoCard(
          question: 'What is a herbivore?',
          answer: 'An animal that eats plants.'),
      DemoCard(
          question: 'What is a carnivore?',
          answer: 'An animal that eats meat.'),
      DemoCard(
          question: 'What is evolution?',
          answer: 'Change in species over generations.'),
      DemoCard(question: 'What is a gene?', answer: 'A unit of heredity.'),
      DemoCard(
          question: 'What is a virus?',
          answer: 'A tiny infectious agent that needs a host cell.'),
    ],
  ),
  DemoSubject(
    title: 'Math Practice',
    subject: 'Mathematics',
    cards: [
      DemoCard(question: 'What is 12 × 8?', answer: '96.'),
      DemoCard(question: 'What is 144 ÷ 12?', answer: '12.'),
      DemoCard(question: 'What is the square root of 81?', answer: '9.'),
      DemoCard(question: 'What is 15% of 200?', answer: '30.'),
      DemoCard(question: 'What is 7²?', answer: '49.'),
      DemoCard(
          question: 'What is the value of π approximately?', answer: '3.14.'),
      DemoCard(
          question: 'What is a prime number?',
          answer: 'A number greater than 1 divisible only by 1 and itself.'),
      DemoCard(question: 'Is 2 a prime number?', answer: 'Yes.'),
      DemoCard(question: 'What is 3x when x = 5?', answer: '15.'),
      DemoCard(
          question: 'What is the area of a rectangle?',
          answer: 'Length × width.'),
      DemoCard(
          question: 'What is the perimeter of a square?', answer: '4 × side.'),
      DemoCard(question: 'What is 1000 minus 375?', answer: '625.'),
      DemoCard(question: 'What is 0.5 as a fraction?', answer: '1/2.'),
      DemoCard(question: 'What is 25% as a decimal?', answer: '0.25.'),
      DemoCard(
          question: 'What is the next number: 2, 4, 8, 16?', answer: '32.'),
    ],
  ),
  DemoSubject(
    title: 'English Vocabulary',
    subject: 'English',
    cards: [
      DemoCard(
          question: 'What is a synonym of "happy"?', answer: 'Glad or joyful.'),
      DemoCard(question: 'What is an antonym of "hot"?', answer: 'Cold.'),
      DemoCard(question: 'What does "quick" mean?', answer: 'Fast.'),
      DemoCard(question: 'What is the plural of "child"?', answer: 'Children.'),
      DemoCard(question: 'What is the past tense of "go"?', answer: 'Went.'),
      DemoCard(question: 'What is the opposite of "early"?', answer: 'Late.'),
      DemoCard(
          question: 'What does "important" mean?',
          answer: 'Something that matters a lot.'),
      DemoCard(
          question: 'What is a noun?',
          answer: 'A word for a person, place, thing, or idea.'),
      DemoCard(question: 'What is a verb?', answer: 'An action word.'),
      DemoCard(
          question: 'What is an adjective?',
          answer: 'A word that describes a noun.'),
      DemoCard(
          question: 'What is the comparative of "good"?', answer: 'Better.'),
      DemoCard(question: 'What is the superlative of "good"?', answer: 'Best.'),
      DemoCard(question: 'What does "because" show?', answer: 'Reason.'),
      DemoCard(question: 'What is the opposite of "strong"?', answer: 'Weak.'),
      DemoCard(
          question: 'What does "study" mean?',
          answer: 'To learn or practice knowledge.'),
    ],
  ),
  DemoSubject(
    title: 'Computer Science',
    subject: 'CS',
    cards: [
      DemoCard(
          question: 'What is Flutter?',
          answer: 'A framework for building cross-platform apps.'),
      DemoCard(question: 'What language does Flutter use?', answer: 'Dart.'),
      DemoCard(
          question: 'What is Firebase?',
          answer: 'A backend platform by Google.'),
      DemoCard(
          question: 'What is authentication?',
          answer: 'Verifying user identity.'),
      DemoCard(
          question: 'What is a database?',
          answer: 'A system for storing and managing data.'),
      DemoCard(
          question: 'What is Firestore?',
          answer: 'A NoSQL cloud database from Firebase.'),
      DemoCard(
          question: 'What is CRUD?', answer: 'Create, Read, Update, Delete.'),
      DemoCard(question: 'What is UI?', answer: 'User Interface.'),
      DemoCard(question: 'What is UX?', answer: 'User Experience.'),
      DemoCard(
          question: 'What is an API?',
          answer: 'A way for software systems to communicate.'),
      DemoCard(
          question: 'What is a variable?',
          answer: 'A named place to store data.'),
      DemoCard(
          question: 'What is a function?', answer: 'Reusable block of code.'),
      DemoCard(
          question: 'What is GitHub?',
          answer: 'A platform for hosting and sharing code.'),
      DemoCard(
          question: 'What is real-time sync?',
          answer: 'Data updates instantly across users/devices.'),
      DemoCard(
          question: 'What is Firebase Storage used for?',
          answer: 'Uploading and storing files like images.'),
    ],
  ),
  DemoSubject(
    title: 'History Quick Facts',
    subject: 'History',
    cards: [
      DemoCard(
          question: 'Who was the first president of the USA?',
          answer: 'George Washington.'),
      DemoCard(
          question: 'What is a civilization?',
          answer: 'A complex human society with culture and organization.'),
      DemoCard(question: 'Where were the pyramids built?', answer: 'Egypt.'),
      DemoCard(
          question: 'What was the Silk Road?',
          answer: 'A trade route connecting East and West.'),
      DemoCard(
          question: 'What is archaeology?',
          answer: 'The study of past human life through artifacts.'),
      DemoCard(
          question: 'What is a monarchy?',
          answer: 'Government ruled by a king or queen.'),
      DemoCard(
          question: 'What is democracy?',
          answer: 'Government where people have political power.'),
      DemoCard(
          question: 'What is a revolution?',
          answer: 'A major political or social change.'),
      DemoCard(
          question: 'What is colonization?',
          answer: 'Control of one territory by another power.'),
      DemoCard(
          question: 'What is independence?',
          answer: 'Freedom from outside control.'),
      DemoCard(
          question: 'What is an empire?',
          answer: 'A large group of territories ruled by one authority.'),
      DemoCard(
          question: 'What is a treaty?',
          answer: 'A formal agreement between countries.'),
      DemoCard(
          question: 'What is culture?',
          answer: 'Shared beliefs, customs, language, and traditions.'),
      DemoCard(
          question: 'What is migration?',
          answer: 'Movement of people from one place to another.'),
      DemoCard(
          question: 'What is a historical source?',
          answer: 'Evidence used to study the past.'),
    ],
  ),
];
