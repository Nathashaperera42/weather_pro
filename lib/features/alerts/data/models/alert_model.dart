import 'package:flutter/material.dart';

class WeatherAlert {
  final String senderName;
  final String event;
  final DateTime start;
  final DateTime end;
  final String description;
  final List<String> tags;

  WeatherAlert({
    required this.senderName,
    required this.event,
    required this.start,
    required this.end,
    required this.description,
    required this.tags,
  });

  factory WeatherAlert.fromJson(Map<String, dynamic> json) {
    return WeatherAlert(
      senderName: json['sender_name'] ?? 'Unknown',
      event: json['event'] ?? 'Unknown Event',
      start: DateTime.fromMillisecondsSinceEpoch((json['start'] ?? 0) * 1000),
      end: DateTime.fromMillisecondsSinceEpoch((json['end'] ?? 0) * 1000),
      description: json['description'] ?? 'No description available',
      tags: List<String>.from(json['tags'] ?? []),
    );
  }

 
  String get severity {
    final eventLower = event.toLowerCase();
    if (eventLower.contains('warning') || eventLower.contains('severe')) {
      return 'severe';
    } else if (eventLower.contains('advisory') || eventLower.contains('alert')) {
      return 'high';
    } else if (eventLower.contains('watch') || eventLower.contains('statement')) {
      return 'medium';
    }
    return 'low';
  }

  
  String get emoji {
    final eventLower = event.toLowerCase();
    if (eventLower.contains('thunder') || eventLower.contains('lightning')) {
      return '⛈️';
    } else if (eventLower.contains('rain') || eventLower.contains('flood')) {
      return '🌧️';
    } else if (eventLower.contains('snow') || eventLower.contains('ice')) {
      return '❄️';
    } else if (eventLower.contains('wind') || eventLower.contains('storm')) {
      return '💨';
    } else if (eventLower.contains('heat') || eventLower.contains('fire')) {
      return '🔥';
    } else if (eventLower.contains('fog') || eventLower.contains('mist')) {
      return '🌫️';
    } else if (eventLower.contains('tornado') || eventLower.contains('hurricane')) {
      return '🌪️';
    } else if (eventLower.contains('dust') || eventLower.contains('sand')) {
      return '💨';
    } else if (eventLower.contains('smoke') || eventLower.contains('haze')) {
      return '💨';
    }
    return '⚠️';
  }

 
  Color get color {
    switch (severity) {
      case 'severe':
        return const Color(0xFFFF5252);
      case 'high':
        return const Color(0xFFFF9800);
      case 'medium':
        return const Color(0xFFFFEB3B);
      case 'low':
        return const Color(0xFF4CAF50);
      default:
        return const Color(0xFF2196F3);
    }
  }

 
  IconData get icon {
    final eventLower = event.toLowerCase();
    if (eventLower.contains('thunder') || eventLower.contains('lightning')) {
      return Icons.flash_on;
    } else if (eventLower.contains('rain') || eventLower.contains('flood')) {
      return Icons.water_drop;
    } else if (eventLower.contains('snow') || eventLower.contains('ice')) {
      return Icons.ac_unit;
    } else if (eventLower.contains('wind') || eventLower.contains('storm')) {
      return Icons.air;
    } else if (eventLower.contains('heat') || eventLower.contains('fire')) {
      return Icons.thermostat;
    } else if (eventLower.contains('fog') || eventLower.contains('mist')) {
      return Icons.blur_on;
    }
    return Icons.warning;
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(start);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${difference.inDays ~/ 7} weeks ago';
    }
  }
}