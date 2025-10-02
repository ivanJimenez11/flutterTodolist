import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../widgets/common_widgets.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? taskToEdit;

  const TaskFormScreen({super.key, this.taskToEdit});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _titleFocusNode = FocusNode();
  bool _isLoading = false;

  bool get _isEditing => widget.taskToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _titleController.text = widget.taskToEdit!.title;
    }

    // Auto-focus the text field when the screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _titleFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  String? _validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a task title';
    }
    if (value.trim().length < 2) {
      return 'Task title must be at least 2 characters long';
    }
    if (value.trim().length > 100) {
      return 'Task title must be less than 100 characters';
    }
    return null;
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final taskProvider = context.read<TaskProvider>();
      bool success;

      if (_isEditing) {
        // Update existing task
        final updatedTask = widget.taskToEdit!.copyWith(
          title: _titleController.text.trim(),
        );
        success = await taskProvider.updateTask(updatedTask);
      } else {
        // Create new task
        success = await taskProvider.addTask(_titleController.text.trim());
      }

      if (mounted) {
        if (success) {
          // Show success message
          CustomSnackBar.showSuccess(
            context: context,
            message: _isEditing
                ? 'Task updated successfully'
                : 'Task added successfully',
          );
          // Navigate back
          Navigator.pop(context);
        } else {
          // Show error message
          final errorMessage = taskProvider.error ?? 'An error occurred';
          CustomSnackBar.showError(context: context, message: errorMessage);
        }
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showError(
          context: context,
          message: 'Error: ${e.toString()}',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showDiscardDialog() {
    final hasChanges = _isEditing
        ? _titleController.text.trim() != widget.taskToEdit!.title
        : _titleController.text.trim().isNotEmpty;

    if (!hasChanges) {
      Navigator.pop(context);
      return;
    }

    ConfirmationDialog.show(
      context: context,
      title: 'Discard Changes',
      content: 'Are you sure you want to discard your changes?',
      confirmText: 'Discard',
      isDestructive: true,
      onConfirm: () {
        Navigator.pop(context); // Close form screen
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _showDiscardDialog();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit Task' : 'Add New Task'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _showDiscardDialog,
          ),
          actions: [
            if (!_isLoading)
              TextButton(
                onPressed: _saveTask,
                child: Text(
                  _isEditing ? 'UPDATE' : 'SAVE',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Task Title Input
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Task Title',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _titleController,
                          focusNode: _titleFocusNode,
                          validator: _validateTitle,
                          maxLines: null,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _saveTask(),
                          decoration: InputDecoration(
                            hintText: 'Enter your task here...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            filled: true,
                            fillColor: Theme.of(context).colorScheme.surface,
                            contentPadding: const EdgeInsets.all(16),
                          ),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_titleController.text.length}/100 characters',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: _titleController.text.length > 100
                                    ? Colors.red
                                    : Theme.of(
                                        context,
                                      ).colorScheme.onSurface.withOpacity(0.6),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Task Information (for editing)
                if (_isEditing) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Task Information',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          _InfoRow(
                            icon: Icons.access_time,
                            label: 'Created',
                            value: _formatDateTime(
                              widget.taskToEdit!.createdAt,
                            ),
                          ),
                          if (widget.taskToEdit!.updatedAt != null) ...[
                            const SizedBox(height: 8),
                            _InfoRow(
                              icon: Icons.edit,
                              label: 'Last Updated',
                              value: _formatDateTime(
                                widget.taskToEdit!.updatedAt!,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          _InfoRow(
                            icon: widget.taskToEdit!.isCompleted
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            label: 'Status',
                            value: widget.taskToEdit!.isCompleted
                                ? 'Completed'
                                : 'Pending',
                            valueColor: widget.taskToEdit!.isCompleted
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                const Spacer(),

                // Save Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveTask,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _isEditing ? 'Update Task' : 'Add Task',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),

                const SizedBox(height: 8),

                // Cancel Button
                TextButton(
                  onPressed: _isLoading ? null : _showDiscardDialog,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        ),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color:
                  valueColor ??
                  Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
