import '../../domain/entities/ticket.dart';

class TicketModel extends Ticket {
  const TicketModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.priority,
    required super.status,
    required super.createdBy,
    super.assignedTo,
    super.adminId,
    super.attachmentUrls,
    super.location,
    required super.createdAt,
    super.updatedAt,
    super.resolvedAt,
    super.closedAt,
    super.creatorName,
    super.assignedToName,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      priority: json['priority'] as String,
      status: json['status'] as String,
      createdBy: json['created_by'] as String,
      assignedTo: json['assigned_to'] as String?,
      adminId: json['admin_id'] as String?,
      attachmentUrls: (json['attachment_urls'] as List<dynamic>?)?.cast<String>(),
      location: json['location'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
      resolvedAt: json['resolved_at'] != null 
          ? DateTime.parse(json['resolved_at'] as String) 
          : null,
      closedAt: json['closed_at'] != null 
          ? DateTime.parse(json['closed_at'] as String) 
          : null,
      creatorName: json['profiles']?['full_name'] as String?,
      assignedToName: json['assigned_profile']?['full_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'status': status,
      'created_by': createdBy,
      'assigned_to': assignedTo,
      'admin_id': adminId,
      'attachment_urls': attachmentUrls,
      'location': location,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
      'closed_at': closedAt?.toIso8601String(),
    };
  }
}