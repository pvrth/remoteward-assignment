class FeedbackEntry {
  const FeedbackEntry({
    required this.id,
    required this.owner,
    required this.name,
    required this.email,
    required this.phone,
    required this.issue,
    required this.description,
    required this.device,
    required this.media,
    required this.createdAt,
  });
  final String id,
      owner,
      name,
      email,
      phone,
      issue,
      description,
      device,
      media,
      createdAt;

  Map<String, Object?> toMap() => {
    'id': id,
    'owner': owner,
    'name': name,
    'email': email,
    'phone': phone,
    'issue': issue,
    'description': description,
    'device': device,
    'media': media,
    'created_at': createdAt,
  };
  static FeedbackEntry fromMap(Map<String, Object?> row) => FeedbackEntry(
    id: row['id']! as String,
    owner: row['owner']! as String,
    name: row['name']! as String,
    email: row['email']! as String,
    phone: row['phone']! as String,
    issue: row['issue']! as String,
    description: row['description']! as String,
    device: row['device']! as String,
    media: row['media']! as String,
    createdAt: row['created_at']! as String,
  );
}
