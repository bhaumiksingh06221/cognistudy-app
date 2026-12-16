enum StudyItemType { note, flashcards, quiz, mindmap }

class StudyItem {
  final String id;
  final StudyItemType type;
  final String title;
  final String category;
  final String date;
  final int progress;
  final bool isFavorite;
  final String? content;

  const StudyItem({
    required this.id,
    required this.type,
    required this.title,
    required this.category,
    required this.date,
    required this.progress,
    this.isFavorite = false,
    this.content,
  });

  StudyItem copyWith({bool? isFavorite, int? progress, String? content}) {
    return StudyItem(
      id: id,
      type: type,
      title: title,
      category: category,
      date: date,
      progress: progress ?? this.progress,
      isFavorite: isFavorite ?? this.isFavorite,
      content: content ?? this.content,
    );
  }
}

class FlashcardItem {
  final String question;
  final String answer;

  const FlashcardItem({required this.question, required this.answer});
}

class QuizQuestionItem {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestionItem({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class MindMapNodeItem {
  final String title;
  final String? notes;
  final List<MindMapNodeItem> children;

  const MindMapNodeItem({
    required this.title,
    this.notes,
    this.children = const [],
  });
}

class StudyTaskItem {
  final String id;
  final String title;
  final String tag;
  bool done;

  StudyTaskItem({
    required this.id,
    required this.title,
    required this.tag,
    this.done = false,
  });
}
