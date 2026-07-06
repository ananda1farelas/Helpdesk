import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'Helpdesk Pro';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Sistem E-Ticketing Terintegrasi';

  // Supabase
  static const String supabaseUrl = 'https://jlshovfnplecpohabwwl.supabase.co';      // GANTI INI
  static const String supabaseAnonKey = 'sb_publishable_VOAqZTi8obW5HcJU6U_WCg_EFAujqEq';      // GANTI INI

  // Storage Buckets
  static const String attachmentsBucket = 'ticket-attachments';

  // Pagination
  static const int itemsPerPage = 20;

  // Ticket Categories
  static const List<String> ticketCategories = [
    'IT Support',
    'Hardware',
    'Software',
    'Network',
    'Lainnya',
  ];

  // Ticket Priorities
  static const List<Map<String, dynamic>> ticketPriorities = [
    {'value': 'low', 'label': 'Rendah', 'color': Color(0xFF10B981)},
    {'value': 'medium', 'label': 'Sedang', 'color': Color(0xFFF59E0B)},
    {'value': 'high', 'label': 'Tinggi', 'color': Color(0xFFF97316)},
    {'value': 'urgent', 'label': 'Darurat', 'color': Color(0xFFEF4444)},
  ];

  // Ticket Statuses
  static const List<Map<String, dynamic>> ticketStatuses = [
    {'value': 'open', 'label': 'Open', 'color': Color(0xFF3B82F6)},
    {'value': 'in_progress', 'label': 'In Progress', 'color': Color(0xFFF59E0B)},
    {'value': 'resolved', 'label': 'Resolved', 'color': Color(0xFF10B981)},
    {'value': 'closed', 'label': 'Closed', 'color': Color(0xFF6B7280)},
  ];

  // User Roles
  static const String roleUser = 'user';
  static const String roleHelpdesk = 'helpdesk';
  static const String roleAdmin = 'admin';

  // Animation Durations
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration pageTransitionDuration = Duration(milliseconds: 400);

  // Error Messages
  static const String errorGeneric = 'Terjadi kesalahan. Silakan coba lagi.';
  static const String errorNetwork = 'Koneksi internet bermasalah.';
  static const String errorAuth = 'Email atau password salah.';
  static const String errorNotFound = 'Data tidak ditemukan.';
  static const String errorUnauthorized = 'Anda tidak memiliki akses.';
}