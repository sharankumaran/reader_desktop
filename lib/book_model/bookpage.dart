// lib/models/book.dart
import 'dart:convert';

class Book {
  final String title;
  final List<PageItem> pages;

  Book({required this.title, required this.pages});

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      title: json['title'] ?? 'Untitled Book',
      pages: (json['pages'] as List<dynamic>)
          .map((e) => PageItem.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'pages': pages.map((e) => e.toJson()).toList(),
  };
}

class PageItem {
  final double pageSizeX;
  final double pageSizeY;
  final List<WidgetItem> widgets;

  PageItem({
    required this.pageSizeX,
    required this.pageSizeY,
    required this.widgets,
  });

  factory PageItem.fromJson(Map<String, dynamic> json) {
    return PageItem(
      pageSizeX: (json['pageSizeX'] ?? 800).toDouble(),
      pageSizeY: (json['pageSizeY'] ?? 1000).toDouble(),
      widgets: (json['widgets'] as List<dynamic>)
          .map((e) => WidgetItem.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'pageSizeX': pageSizeX,
    'pageSizeY': pageSizeY,
    'widgets': widgets.map((e) => e.toJson()).toList(),
  };
}

class WidgetItem {
  final String type;
  final double left;
  final double top;
  final double width;
  final double height;
  final Map<String, dynamic> props;

  WidgetItem({
    required this.type,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.props,
  });

  factory WidgetItem.fromJson(Map<String, dynamic> json) {
    return WidgetItem(
      type: json['type'] ?? 'textblock',
      left: (json['left'] ?? 0).toDouble(),
      top: (json['top'] ?? 0).toDouble(),
      width: (json['width'] ?? 100).toDouble(),
      height: (json['height'] ?? 100).toDouble(),
      props: Map<String, dynamic>.from(json['props'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'left': left,
    'top': top,
    'width': width,
    'height': height,
    'props': props,
  };
}
