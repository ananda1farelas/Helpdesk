import 'package:equatable/equatable.dart';

class Ticket extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final String priority;
  final String status;
  final String createdBy;
  final String? assignedTo;
  final String? adminId;
  final List<String>? attachmentUrls;
  final String? location;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? resolvedAt;
  final DateTime? closedAt;
  final String? creatorName;
  final String? assignedToName;

  const Ticket({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.createdBy,
    this.assignedTo,
    this.adminId,
    this.attachmentUrls,
    this.location,
    required this.createdAt,
    this.updatedAt,
    this.resolvedAt,
    this.closedAt,
    this.creatorName,
    this.assignedToName,
  });

  Ticket copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? priority,
    String? status,
    String? createdBy,
    String? assignedTo,
    String? adminId,
    List<String>? attachmentUrls,
    String? location,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    DateTime? closedAt,
    String? creatorName,
    String? assignedToName,
  }) {
    return Ticket(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      assignedTo: assignedTo ?? this.assignedTo,
      adminId: adminId ?? this.adminId,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      closedAt: closedAt ?? this.closedAt,
      creatorName: creatorName ?? this.creatorName,
      assignedToName: assignedToName ?? this.assignedToName,
    );
  }

  @override
  List<Object?> get props => [
        id, title, description, category, priority, status,
        createdBy, assignedTo, adminId, createdAt,
      ];
}