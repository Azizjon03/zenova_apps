// Tree Action Item Model
// Represents a node in the hierarchical tree structure (3-level)
// Used for Sheets 1, 3, 4, 5

class TreeActionItem {
  final String id;
  final String name;
  final String? note;
  final List<TreeActionItem>? children;

  TreeActionItem({
    required this.id,
    required this.name,
    this.note,
    this.children,
  });

  factory TreeActionItem.fromJson(Map<String, dynamic> json) {
    return TreeActionItem(
      id: json['id'] as String,
      name: json['name'] as String,
      note: json['note'] as String?,
      children: json['children'] != null
          ? (json['children'] as List)
              .map((e) => TreeActionItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (note != null) 'note': note,
        if (children != null)
          'children': children!.map((e) => e.toJson()).toList(),
      };

  bool get hasChildren => children != null && children!.isNotEmpty;
  bool get isLeaf => !hasChildren;

  @override
  String toString() => 'TreeActionItem(id: $id, name: $name)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TreeActionItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Simple Status Item Model
/// Used for Sheet 2 (Outgoing Negative) - 1-level list
class SimpleStatusItem {
  final String id;
  final String name;
  final String? description;

  SimpleStatusItem({
    required this.id,
    required this.name,
    this.description,
  });

  factory SimpleStatusItem.fromJson(Map<String, dynamic> json) {
    return SimpleStatusItem(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (description != null) 'description': description,
      };

  @override
  String toString() => 'SimpleStatusItem(id: $id, name: $name)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SimpleStatusItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
