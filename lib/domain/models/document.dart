/// A text document. [path] is null until the document is saved for the
/// first time.
class Document {
  const Document({
    required this.path,
    required this.name,
    required this.content,
  });

  const Document.untitled() : path = null, name = 'Untitled.md', content = '';

  final String? path;
  final String name;
  final String content;

  Document copyWith({String? path, String? name, String? content}) => Document(
    path: path ?? this.path,
    name: name ?? this.name,
    content: content ?? this.content,
  );
}
