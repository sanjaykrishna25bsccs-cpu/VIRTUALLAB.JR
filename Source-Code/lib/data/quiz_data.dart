import '../models/quiz_question.dart';

class QuizData {
  static const List<QuizQuestion> questions = [
    QuizQuestion(
      id: 'q1',
      topic: 'Electricity',
      question: 'What is needed for a bulb to light up in a simple circuit?',
      options: ['A broken wire', 'A complete closed circuit', 'Only a switch', 'Only a battery holder'],
      correctIndex: 1,
      explanation: 'Electric current can flow and light the bulb only when the circuit forms a complete closed loop.',
    ),
    QuizQuestion(
      id: 'q2',
      topic: 'Electricity',
      question: 'What does a switch do in an electrical circuit?',
      options: ['Stores electricity', 'Opens or closes the circuit path', 'Changes the bulb color', 'Makes wires longer'],
      correctIndex: 1,
      explanation: 'A switch controls electric current by opening (breaking) or closing (completing) the circuit.',
    ),
    QuizQuestion(
      id: 'q3',
      topic: 'Electricity',
      question: 'Which part provides the electrical energy in a simple battery circuit?',
      options: ['The switch', 'The battery', 'The glass bulb cover', 'The plastic tape'],
      correctIndex: 1,
      explanation: 'The battery acts as the power source, pushing electric current around the wires.',
    ),
    QuizQuestion(
      id: 'q4',
      topic: 'Chemistry',
      question: 'Which gas creates the fizzing bubbles when vinegar reacts with baking soda?',
      options: ['Oxygen', 'Carbon dioxide', 'Hydrogen', 'Nitrogen'],
      correctIndex: 1,
      explanation: 'Vinegar (acid) reacts with baking soda (base) to release carbon dioxide (CO₂) gas bubbles.',
    ),
    QuizQuestion(
      id: 'q5',
      topic: 'Chemistry',
      question: 'Why does oil float on top of water when mixed?',
      options: ['Oil is heavier than water', 'Oil is less dense and does not mix with water', 'Water dissolves oil', 'Oil turns into gas'],
      correctIndex: 1,
      explanation: 'Water and oil are immiscible (do not mix), and oil is less dense, so it forms a layer on top.',
    ),
    QuizQuestion(
      id: 'q6',
      topic: 'Chemistry',
      question: 'What happens when lemon juice (an acid) is added to red cabbage indicator?',
      options: ['It stays completely clear', 'It turns bright pink or red', 'It freezes instantly', 'It turns into oil'],
      correctIndex: 1,
      explanation: 'Red cabbage juice is a natural pH indicator that shifts from purple to pink/red in acidic liquids.',
    ),
    QuizQuestion(
      id: 'q7',
      topic: 'Plants',
      question: 'Which process do plants use to make food using sunlight?',
      options: ['Photosynthesis', 'Evaporation', 'Curdling', 'Melting'],
      correctIndex: 0,
      explanation: 'During photosynthesis, green leaves use sunlight, water, and carbon dioxide to make food.',
    ),
    QuizQuestion(
      id: 'q8',
      topic: 'Plants',
      question: 'What may happen if a plant gets almost no water for a long time?',
      options: ['It grows taller faster', 'It turns into a rock', 'It wilts and struggles', 'It blooms extra flowers'],
      correctIndex: 2,
      explanation: 'Water keeps plant cells firm and carries nutrients. Without water, a plant wilts.',
    ),
    QuizQuestion(
      id: 'q9',
      topic: 'Safety',
      question: 'Why should we follow safety rules during real science experiments?',
      options: ['To skip learning', 'To stay safe and prevent accidents', 'To make labs slower', 'To waste materials'],
      correctIndex: 1,
      explanation: 'Following safety rules protects students, teachers, and lab equipment during hands-on science.',
    ),
  ];
}
