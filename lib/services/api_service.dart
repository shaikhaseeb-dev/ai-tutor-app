// services/api_service.dart
//
// 100 % offline mock service.
// Simulates network latency with Future.delayed so the UI behaves exactly
// as it would against a real API.  Swap _mockDb and the two public methods
// for real HTTP calls whenever you are ready.

import 'dart:math';
import '../models/learning_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Custom exception — mirrors what a real HTTP layer would throw.
// ─────────────────────────────────────────────────────────────────────────────
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

// ─────────────────────────────────────────────────────────────────────────────
// Mock content database — keyed by normalised topic keyword.
// Add as many topics as you like following the same shape.
// ─────────────────────────────────────────────────────────────────────────────
const Map<String, Map<String, dynamic>> _mockDb = {
  // ── Mathematics ────────────────────────────────────────────────────────────
  'math': {
    'explanation':
        'Mathematics is the study of numbers, patterns, and logical reasoning. '
        'It is used everywhere — from calculating change at a shop to designing '
        'bridges. Core areas include arithmetic, algebra, geometry, and calculus. '
        'Think of maths as a universal language that lets us describe the world '
        'precisely and solve real problems step by step.',
    'questions': [
      {
        'question': 'What is 15 × 8?',
        'answer': '120',
      },
      {
        'question':
            'If a rectangle is 6 cm wide and 9 cm long, what is its area?',
        'answer': '54 square centimetres',
      },
      {
        'question': 'What is the square root of 144?',
        'answer': '12',
      },
    ],
  },

  // ── Fractions ──────────────────────────────────────────────────────────────
  'fraction': {
    'explanation':
        'A fraction represents a part of a whole. It is written as two numbers '
        'separated by a line — the numerator (top) tells you how many parts you '
        'have, and the denominator (bottom) tells you how many equal parts the '
        'whole is divided into.  For example, ¾ means "3 out of 4 equal parts". '
        'Fractions can be added, subtracted, multiplied, and divided just like '
        'whole numbers, although they need a common denominator for addition and '
        'subtraction.',
    'questions': [
      {
        'question': 'What is ½ + ¼?',
        'answer': '¾ (three-quarters)',
      },
      {
        'question': 'What is the numerator in the fraction ⅗?',
        'answer': '3',
      },
      {
        'question': 'Simplify 8/12 to its lowest terms.',
        'answer': '2/3',
      },
    ],
  },

  // ── Science ────────────────────────────────────────────────────────────────
  'science': {
    'explanation':
        'Science is the systematic study of the natural world through observation '
        'and experimentation. It is divided into branches such as physics '
        '(forces and energy), chemistry (matter and reactions), and biology '
        '(living organisms). Scientists form hypotheses, design experiments, '
        'collect data, and draw conclusions — a process called the scientific '
        'method.',
    'questions': [
      {
        'question': 'What is the chemical symbol for water?',
        'answer': 'H₂O',
      },
      {
        'question':
            'What force keeps planets in orbit around the Sun?',
        'answer': 'Gravity',
      },
      {
        'question': 'What is the powerhouse of the cell?',
        'answer': 'The mitochondria',
      },
    ],
  },

  // ── Physics ───────────────────────────────────────────────────────────────
  'physics': {
    'explanation':
        'Physics explores how the universe works at a fundamental level — from '
        'subatomic particles to galaxies. Key concepts include Newton\'s laws of '
        'motion, electromagnetism, thermodynamics, and quantum mechanics. '
        'Einstein\'s famous equation E = mc² shows that mass and energy are '
        'interchangeable, which underpins nuclear energy and modern astrophysics.',
    'questions': [
      {
        'question': 'What is Newton\'s first law of motion?',
        'answer':
            'An object at rest stays at rest and an object in motion stays in '
                'motion unless acted on by an external force.',
      },
      {
        'question': 'What does E = mc² represent?',
        'answer':
            'Energy equals mass multiplied by the speed of light squared.',
      },
      {
        'question': 'What is the unit of electrical resistance?',
        'answer': 'Ohm (Ω)',
      },
    ],
  },

  // ── Chemistry ─────────────────────────────────────────────────────────────
  'chemistry': {
    'explanation':
        'Chemistry is the science of matter — what things are made of and how '
        'they change. Atoms are the smallest units of an element, and they '
        'combine to form molecules. Chemical reactions rearrange atoms, '
        'releasing or absorbing energy. The periodic table organises all known '
        'elements by their atomic number and chemical properties.',
    'questions': [
      {
        'question': 'How many elements are in the periodic table?',
        'answer': '118',
      },
      {
        'question': 'What is the atomic number of Carbon?',
        'answer': '6',
      },
      {
        'question':
            'What type of bond involves the sharing of electron pairs?',
        'answer': 'Covalent bond',
      },
    ],
  },

  // ── Biology ───────────────────────────────────────────────────────────────
  'biology': {
    'explanation':
        'Biology is the study of living organisms and their interactions with '
        'the environment. It covers everything from the molecular machinery '
        'inside a single cell to the complex ecosystems of rainforests. Key '
        'topics include genetics (DNA and heredity), evolution, ecology, and '
        'human anatomy and physiology.',
    'questions': [
      {
        'question': 'What molecule carries genetic information in most organisms?',
        'answer': 'DNA (deoxyribonucleic acid)',
      },
      {
        'question':
            'What process do plants use to convert sunlight into food?',
        'answer': 'Photosynthesis',
      },
      {
        'question': 'How many chromosomes do humans typically have?',
        'answer': '46 (23 pairs)',
      },
    ],
  },

  // ── History ───────────────────────────────────────────────────────────────
  'history': {
    'explanation':
        'History is the study of past events, people, and societies. It helps '
        'us understand how the modern world came to be and learn from both '
        'successes and mistakes. Historians use primary sources like letters and '
        'artefacts alongside secondary sources to piece together what happened '
        'and why it matters today.',
    'questions': [
      {
        'question': 'In which year did World War II end?',
        'answer': '1945',
      },
      {
        'question': 'Who was the first President of the United States?',
        'answer': 'George Washington',
      },
      {
        'question':
            'Which empire built the Colosseum in Rome?',
        'answer': 'The Roman Empire',
      },
    ],
  },

  // ── Geography ─────────────────────────────────────────────────────────────
  'geography': {
    'explanation':
        'Geography studies the Earth\'s landscapes, environments, and peoples. '
        'Physical geography looks at natural features — mountains, rivers, '
        'climates — while human geography examines how people live, migrate, '
        'and organise societies. Together they explain why cities grow where '
        'they do, why some countries are wealthier, and how climate change '
        'reshapes our world.',
    'questions': [
      {
        'question': 'What is the longest river in the world?',
        'answer': 'The Nile (approximately 6,650 km)',
      },
      {
        'question': 'Which is the largest continent by area?',
        'answer': 'Asia',
      },
      {
        'question': 'What is the capital city of Australia?',
        'answer': 'Canberra',
      },
    ],
  },

  // ── Computer science ───────────────────────────────────────────────────────
  'computer': {
    'explanation':
        'Computer science is the study of computation, algorithms, and '
        'information. It covers programming, data structures, operating systems, '
        'networking, artificial intelligence, and more. At its core, a computer '
        'processes binary data (0s and 1s) following precise instructions called '
        'programs. Understanding CS empowers you to build the software that runs '
        'the modern world.',
    'questions': [
      {
        'question': 'What does CPU stand for?',
        'answer': 'Central Processing Unit',
      },
      {
        'question': 'In binary, what does the number 1010 equal in decimal?',
        'answer': '10',
      },
      {
        'question':
            'What data structure uses LIFO (Last In, First Out) order?',
        'answer': 'A stack',
      },
    ],
  },

  // ── English ───────────────────────────────────────────────────────────────
  'english': {
    'explanation':
        'English language study covers grammar, vocabulary, reading comprehension, '
        'and writing skills. Understanding parts of speech (nouns, verbs, '
        'adjectives…), sentence structure, and punctuation helps you communicate '
        'clearly. Literature analysis builds critical thinking by exploring '
        'themes, character, and author intent in novels, poems, and plays.',
    'questions': [
      {
        'question': 'What is a synonym for "happy"?',
        'answer': 'Joyful, content, or elated (any one accepted)',
      },
      {
        'question': 'What punctuation mark ends a question?',
        'answer': 'A question mark (?)',
      },
      {
        'question': 'Name the literary device where a word imitates a sound.',
        'answer': 'Onomatopoeia',
      },
    ],
  },

  // ── Gravity ───────────────────────────────────────────────────────────────
  'gravity': {
    'explanation':
        'Gravity is a fundamental force of nature that attracts objects with '
        'mass toward each other. On Earth, gravity gives weight to physical '
        'objects and causes them to fall toward the ground at 9.8 m/s². '
        'Isaac Newton described gravity mathematically, and Albert Einstein '
        'later explained it as a curvature of space-time caused by mass and '
        'energy.',
    'questions': [
      {
        'question': 'What is Earth\'s approximate gravitational acceleration?',
        'answer': '9.8 m/s²',
      },
      {
        'question': 'Who formulated the law of universal gravitation?',
        'answer': 'Isaac Newton',
      },
      {
        'question':
            'What happens to gravitational force as distance between two '
                'objects doubles?',
        'answer': 'It decreases to one-quarter of its original strength.',
      },
    ],
  },

  // ── Solar System ──────────────────────────────────────────────────────────
  'solar': {
    'explanation':
        'The Solar System consists of the Sun and everything gravitationally '
        'bound to it: eight planets, dozens of moons, asteroid belts, comets, '
        'and dwarf planets. The four inner rocky planets are Mercury, Venus, '
        'Earth, and Mars. The four outer gas/ice giants are Jupiter, Saturn, '
        'Uranus, and Neptune. Earth is the only known planet to harbour life.',
    'questions': [
      {
        'question': 'How many planets are in our Solar System?',
        'answer': 'Eight',
      },
      {
        'question': 'Which planet has the most moons?',
        'answer': 'Saturn (currently 146 confirmed moons)',
      },
      {
        'question': 'What is the closest planet to the Sun?',
        'answer': 'Mercury',
      },
    ],
  },

  // ── DNA ───────────────────────────────────────────────────────────────────
  'dna': {
    'explanation':
        'DNA (deoxyribonucleic acid) is the molecule that contains the genetic '
        'instructions for all living organisms. It is shaped like a double helix '
        '— two strands twisted around each other. The sequence of four chemical '
        'bases (Adenine, Thymine, Guanine, Cytosine) encodes all the information '
        'needed to build and run an organism. Genes are specific segments of '
        'DNA that code for proteins.',
    'questions': [
      {
        'question': 'What shape is the DNA molecule?',
        'answer': 'Double helix',
      },
      {
        'question': 'Name the four bases found in DNA.',
        'answer': 'Adenine, Thymine, Guanine, and Cytosine',
      },
      {
        'question': 'Where is DNA found in a human cell?',
        'answer': 'Mainly in the nucleus (also a small amount in mitochondria)',
      },
    ],
  },

  // ── Water Cycle ───────────────────────────────────────────────────────────
  'water': {
    'explanation':
        'The water cycle (hydrological cycle) describes the continuous movement '
        'of water on, above, and below Earth\'s surface. The main stages are: '
        'evaporation (water turns to vapour from oceans and lakes), condensation '
        '(vapour cools to form clouds), precipitation (rain or snow falls), and '
        'collection (water gathers in rivers, lakes, and groundwater). This '
        'cycle is essential for distributing fresh water across the planet.',
    'questions': [
      {
        'question': 'What process turns liquid water into water vapour?',
        'answer': 'Evaporation',
      },
      {
        'question':
            'What is it called when water vapour cools and turns back into '
                'liquid droplets to form clouds?',
        'answer': 'Condensation',
      },
      {
        'question': 'Name two forms of precipitation.',
        'answer': 'Rain and snow (also sleet or hail)',
      },
    ],
  },
};

// ─────────────────────────────────────────────────────────────────────────────
// Fallback content for topics not in the database.
// ─────────────────────────────────────────────────────────────────────────────
Map<String, dynamic> _buildFallback(String topic) => {
      'explanation':
          '$topic is a fascinating subject with many layers to explore. '
          'Experts in this field study core principles, apply them to '
          'real-world problems, and constantly push the boundaries of knowledge. '
          'A strong foundation starts with understanding key definitions and '
          'concepts before moving to more advanced ideas. Keep asking questions '
          '— curiosity is the engine of all learning!',
      'questions': [
        {
          'question': 'How would you define "$topic" in your own words?',
          'answer':
              'Any clear, thoughtful definition that captures the key idea.',
        },
        {
          'question': 'Can you give a real-world example related to "$topic"?',
          'answer':
              'Any relevant, specific example from everyday life or current '
                  'events is accepted.',
        },
        {
          'question':
              'Why do you think understanding "$topic" is important today?',
          'answer':
              'Any well-reasoned explanation that shows awareness of the '
                  'topic\'s relevance or impact.',
        },
      ],
    };

// ─────────────────────────────────────────────────────────────────────────────
// Positive feedback phrases the evaluator cycles through.
// ─────────────────────────────────────────────────────────────────────────────
const _correctPhrases = [
  'Excellent work! That is exactly right. 🎉',
  'Perfect! You clearly understand this concept. ✅',
  'Spot on! Keep up the great work. 🌟',
  'Correct! Your knowledge is impressive. 💡',
  'Outstanding! That\'s the perfect answer. 🏆',
];

const _incorrectPhrases = [
  'Not quite — review the explanation and try again next time.',
  'Close, but not exactly right. The key idea is worth revisiting.',
  'That wasn\'t correct, but every mistake is a learning opportunity!',
  'Not right this time — but now you know what to focus on. 📖',
  'Keep going! Mistakes are how we grow. Review this one carefully.',
];

// ─────────────────────────────────────────────────────────────────────────────
// The service class — the only place in the app that "talks to the AI".
// ─────────────────────────────────────────────────────────────────────────────
class ApiService {
  final _rng = Random();

  /// Simulates fetching lesson content for [topic].
  /// Delay mimics a real network round-trip.
  Future<LearningContent> fetchLearningContent(String topic) async {
    // Simulate 1.2 – 2.0 s network latency
    await Future.delayed(
      Duration(milliseconds: 1200 + _rng.nextInt(800)),
    );

    final key = _resolveKey(topic);
    final data = _mockDb[key] ?? _buildFallback(topic);

    return LearningContent.fromJson(topic, data);
  }

  /// Simulates evaluating the user's answers and returning feedback.
  Future<List<AnswerResult>> fetchFeedback({
    required List<Question> questions,
    required List<String> userAnswers,
  }) async {
    // Simulate 0.8 – 1.4 s evaluation delay
    await Future.delayed(
      Duration(milliseconds: 800 + _rng.nextInt(600)),
    );

    return List.generate(questions.length, (i) {
      final userAns = (i < userAnswers.length ? userAnswers[i] : '').trim();
      final correct = _isCorrect(userAns, questions[i].answer);
      final phrases = correct ? _correctPhrases : _incorrectPhrases;
      return AnswerResult(
        question: questions[i],
        userAnswer: userAns,
        isCorrect: correct,
        feedback: phrases[_rng.nextInt(phrases.length)],
      );
    });
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  /// Maps a free-form topic string to a database key.
  String _resolveKey(String topic) {
    final t = topic.toLowerCase();
    if (t.contains('math') || t.contains('algebra') || t.contains('calculus') ||
        t.contains('arithmetic') || t.contains('number')) return 'math';
    if (t.contains('fraction')) return 'fraction';
    if (t.contains('physics') || t.contains('motion') || t.contains('force')) {
      return 'physics';
    }
    if (t.contains('chem')) return 'chemistry';
    if (t.contains('bio') || t.contains('cell') || t.contains('evolution') ||
        t.contains('genetic')) return 'biology';
    if (t.contains('science') || t.contains('experiment')) return 'science';
    if (t.contains('hist') || t.contains('war') || t.contains('ancient')) {
      return 'history';
    }
    if (t.contains('geo') || t.contains('country') || t.contains('map') ||
        t.contains('continent')) return 'geography';
    if (t.contains('comput') || t.contains('program') || t.contains('code') ||
        t.contains('software') || t.contains('algorithm')) return 'computer';
    if (t.contains('english') || t.contains('grammar') || t.contains('liter')) {
      return 'english';
    }
    if (t.contains('gravity') || t.contains('gravit')) return 'gravity';
    if (t.contains('solar') || t.contains('planet') || t.contains('space') ||
        t.contains('astrono')) return 'solar';
    if (t.contains('dna') || t.contains('gene') || t.contains('chrom')) {
      return 'dna';
    }
    if (t.contains('water') || t.contains('hydro') || t.contains('rain') ||
        t.contains('cycle')) return 'water';
    return ''; // triggers fallback
  }

  /// Lenient correctness check — case-insensitive, ignores punctuation,
  /// and accepts partial key-word matches so students aren't penalised for
  /// minor phrasing differences.
  bool _isCorrect(String user, String expected) {
    if (user.isEmpty) return false;

    final u = _normalise(user);
    final e = _normalise(expected);

    // Exact match after normalisation
    if (u == e) return true;

    // The expected answer contains the user answer (or vice versa)
    if (e.contains(u) || u.contains(e)) return true;

    // Keyword overlap: at least half the significant words match
    final eWords = e.split(' ').where((w) => w.length > 2).toSet();
    final uWords = u.split(' ').where((w) => w.length > 2).toSet();
    if (eWords.isEmpty) return false;
    final overlap = eWords.intersection(uWords).length;
    return overlap / eWords.length >= 0.5;
  }

  String _normalise(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
