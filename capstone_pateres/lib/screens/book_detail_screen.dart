import 'package:flutter/material.dart';
import 'package:capstone_pateres/models/book.dart';

class BookDetailScreen extends StatefulWidget {
  final Book book;
  final Future<void> Function(Book, String, bool) onStatusChanged;

  const BookDetailScreen({
    super.key,
    required this.book,
    required this.onStatusChanged,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _borrowerController = TextEditingController();
  bool _isSaving = false;

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _handleBorrow() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _borrowerController.text.trim();

    setState(() => _isSaving = true);
    try {
      await widget.onStatusChanged(widget.book, name, true);
      _borrowerController.clear();
      if (!mounted) return; 
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Borrowed "${widget.book.title}" successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving to Firebase: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handleReturn() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Return Book'),
        content: Text('Mark "${widget.book.title}" as returned?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final previousBorrower = widget.book.borrowerName ?? 'Student Borrower';

    setState(() => _isSaving = true);
    try {
      await widget.onStatusChanged(widget.book, previousBorrower, false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Returned "${widget.book.title}" successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating Firebase: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _borrowerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Chip(
                          label: Text(book.category),
                          visualDensity: VisualDensity.compact,
                        ),
                        Text(
                          'ID: ${book.id}',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      book.title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'By ${book.author}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      book.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          book.isBorrowed
                              ? Icons.schedule
                              : Icons.check_circle_outline,
                          color: book.isBorrowed ? Colors.red : Colors.green,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          book.isBorrowed
                              ? 'Currently Borrowed'
                              : 'Available to Borrow',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: book.isBorrowed ? Colors.red : Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (book.isBorrowed) ...[
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: const Icon(Icons.person_outline),
                        title: const Text('Borrowed By'),
                        subtitle: Text(book.borrowerName ?? 'N/A'),
                      ),
                      if (book.borrowedDate != null)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          leading: const Icon(Icons.calendar_today_outlined),
                          title: const Text('Date Borrowed'),
                          subtitle: Text(_formatDate(book.borrowedDate!)),
                        ),
                      if (book.dueDate != null)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          leading: const Icon(Icons.event_busy, color: Colors.red),
                          title: const Text('Due Date'),
                          subtitle: Text(
                            _formatDate(book.dueDate!),
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _isSaving ? null : _handleReturn,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.assignment_return),
                          label: Text(_isSaving ? 'Updating...' : 'Return Book'),
                        ),
                      ),
                    ] else ...[
                      Form(
                        key: _formKey,
                        child: TextFormField(
                          controller: _borrowerController,
                          enabled: !_isSaving,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Student Name or ID',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.badge_outlined),
                            hintText: 'e.g. Adrian Pateres or 20-1234-567',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter borrower name or student ID';
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) {
                            if (!_isSaving) _handleBorrow();
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _isSaving ? null : _handleBorrow,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.book),
                          label: Text(_isSaving
                              ? 'Saving...'
                              : 'Borrow Book (7 Days Due)'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}