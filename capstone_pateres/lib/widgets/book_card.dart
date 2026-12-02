import 'package:flutter/material.dart';
import 'package:capstone_pateres/models/book.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;

  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
  });

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _dueStatusText(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final difference = due.difference(today).inDays;

    if (difference < 0) {
      return 'Overdue by ${difference.abs()} day(s)';
    } else if (difference == 0) {
      return 'Due today';
    }
    return 'Due in $difference day(s)';
  }

  @override
  Widget build(BuildContext context) {
    final isOverdue = book.isBorrowed &&
        book.dueDate != null &&
        book.dueDate!.isBefore(DateTime.now());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: book.isBorrowed
              ? Colors.red.shade100
              : Colors.green.shade100,
          child: Icon(
            book.isBorrowed ? Icons.book_outlined : Icons.menu_book,
            color:
                book.isBorrowed ? Colors.red.shade800 : Colors.green.shade800,
          ),
        ),
        title: Text(
          book.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text('${book.author} •${book.category}'),
            if (book.isBorrowed && book.dueDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Due: ${_formatDate(book.dueDate!)} (${_dueStatusText(book.dueDate!)}) •${book.borrowerName}',
                  style: TextStyle(
                    color: isOverdue
                        ? Colors.red.shade900
                        : Colors.orange.shade900,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        trailing: Chip(
          label: Text(
            book.isBorrowed ? 'Borrowed' : 'Available',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color:
                  book.isBorrowed ? Colors.red.shade900 : Colors.green.shade900,
            ),
          ),
          backgroundColor:
              book.isBorrowed ? Colors.red.shade50 : Colors.green.shade50,
          side: BorderSide.none,
        ),
      ),
    );
  }
}