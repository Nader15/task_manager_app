import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../domain/entities/task_entity.dart';
import '../cubit/task_cubit.dart';
import '../cubit/task_states.dart';
import '../widgets/task_list_item.dart';
import '../widgets/search_bar_widget.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({Key? key}) : super(key: key);

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedType;
  bool? _selectedStatus;
  String _sortBy = 'createdAt';
  bool _ascending = false;

  @override
  void initState() {
    super.initState();
    context.read<TaskCubit>().loadTasks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSnackBar(SnackBar snackBar) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  void _showEnhancedSnackBar({
    required String message,
    required bool isSuccess,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final snackBar = SnackBar(
      content: CustomSnackBar(
        message: message,
        isSuccess: isSuccess,
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      duration: Duration(seconds: isSuccess ? 3 : 4),
      dismissDirection: DismissDirection.horizontal,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    );

    _showSnackBar(snackBar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Manager'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          if (_hasFiltersActive())
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<TaskCubit>().resetFilters();
              _searchController.clear();
              setState(() {
                _selectedType = null;
                _selectedStatus = null;
              });
            },
            tooltip: 'Reset Filters',
          ),
          IconButton(
            icon: const Icon(Icons.file_upload),
            onPressed: _showImportDialog,
            tooltip: 'Import Sample Data',
          ),
        ],
      ),
      body: Column(
        children: [
          BlocBuilder<TaskCubit, TaskState>(
            builder: (context, state) {
              int totalTasks = 0;
              int completedTasks = 0;
              int pendingTasks = 0;

              if (state is TaskLoaded) {
                totalTasks = state.tasks.length;
                completedTasks =
                    state.tasks.where((task) => task.isCompleted).length;
                pendingTasks = totalTasks - completedTasks;
              }

              return _buildStatsCard(totalTasks, completedTasks, pendingTasks);
            },
          ),
          SearchBarWidget(
            controller: _searchController,
            onChanged: (query) {
              context.read<TaskCubit>().searchTasks(query);
            },
            onFilterPressed: _showFilterDialog,
          ),
          _buildActiveFiltersChips(),
          Expanded(
            child: BlocConsumer<TaskCubit, TaskState>(
              listener: (context, state) {
                if (state is TaskError) {
                  _showEnhancedSnackBar(
                    message: state.message,
                    isSuccess: false,
                    actionLabel: 'Dismiss',
                    onAction: () {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    },
                  );
                } else if (state is TaskOperationSuccess) {
                  _showEnhancedSnackBar(
                    message: state.message,
                    isSuccess: true,
                    actionLabel: 'OK',
                    onAction: () {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    },
                  );
                }
              },
              builder: (context, state) {
                if (state is TaskLoading) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading your tasks...'),
                      ],
                    ),
                  );
                } else if (state is TaskLoaded) {
                  if (state.tasks.isEmpty) {
                    return _buildEmptyState();
                  }
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          border: const Border(
                            bottom: BorderSide(color: Colors.grey, width: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${state.tasks.length} task${state.tasks.length != 1 ? 's' : ''}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                            IconButton(
                                onPressed: _confirmDeleteAll,
                                icon: Row(
                                  children: [
                                    Text(
                                      'Delete all',
                                      style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.red.shade600),
                                    ),
                                    SizedBox(width: 4),
                                    Icon(
                                      Icons.delete_forever,
                                      size: 18,
                                      color: Colors.red.shade600,
                                    ),
                                  ],
                                ),
                              tooltip: 'Delete All Tasks',
                            )
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: state.tasks.length,
                          itemBuilder: (context, index) {
                            final task = state.tasks[index];
                            return TaskListItem(
                              task: task,
                              onTap: () => _showEditTaskDialog(task),
                              onToggleComplete: () {
                                context.read<TaskCubit>().updateTask(
                                      task.copyWith(
                                        isCompleted: !task.isCompleted,
                                        updatedAt: DateTime.now(),
                                      ),
                                    );
                              },
                              onDelete: () => _confirmDelete(task.id!),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                }
                return _buildErrorState();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add New Task',
        onPressed: _showAddTaskDialog,
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddTaskDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String selectedType = 'Personal';

    showDialog(
      context: context,
      builder: (dialogContext) => _EnhancedDialog(
        title: 'Create New Task',
        icon: Icons.add_task,
        iconColor: Colors.green,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextFieldWithIcon(
              controller: titleController,
              label: 'Task Title',
              hint: 'Enter task title',
              icon: Icons.title,
              isRequired: true,
            ),
            const SizedBox(height: 16),
            _buildTextFieldWithIcon(
              controller: descController,
              label: 'Description',
              hint: 'Enter task description (optional)',
              icon: Icons.description,
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            _buildDropdownWithIcon(
              value: selectedType,
              label: 'Task Type',
              icon: Icons.category,
              items: const [
                DropdownMenuItem(value: 'Personal', child: Text('Personal')),
                DropdownMenuItem(value: 'Work', child: Text('Work')),
              ],
              onChanged: (value) {
                if (value != null) selectedType = value;
              },
            ),
          ],
        ),
        actions: [
          _DialogButton(
            text: 'Cancel',
            onPressed: () => Navigator.pop(dialogContext),
            isPrimary: false,
          ),
          _DialogButton(
            text: 'Create Task',
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                final task = TaskEntity(
                  title: titleController.text,
                  description: descController.text,
                  taskType: selectedType,
                  isCompleted: false,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );
                context.read<TaskCubit>().addTask(task);
                Navigator.pop(dialogContext);
              }
            },
            isPrimary: true,
            backgroundColor: Colors.green,
          ),
        ],
      ),
    );
  }

  void _showEditTaskDialog(TaskEntity task) {
    final titleController = TextEditingController(text: task.title);
    final descController = TextEditingController(text: task.description);
    String selectedType = task.taskType;

    showDialog(
      context: context,
      builder: (dialogContext) => _EnhancedDialog(
        title: 'Edit Task',
        icon: Icons.edit_note,
        iconColor: Colors.blue,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextFieldWithIcon(
              controller: titleController,
              label: 'Task Title',
              hint: 'Enter task title',
              icon: Icons.title,
              isRequired: true,
            ),
            const SizedBox(height: 16),
            _buildTextFieldWithIcon(
              controller: descController,
              label: 'Description',
              hint: 'Enter task description',
              icon: Icons.description,
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            _buildDropdownWithIcon(
              value: selectedType,
              label: 'Task Type',
              icon: Icons.category,
              items: const [
                DropdownMenuItem(value: 'Personal', child: Text('Personal')),
                DropdownMenuItem(value: 'Work', child: Text('Work')),
              ],
              onChanged: (value) {
                if (value != null) selectedType = value;
              },
            ),
          ],
        ),
        actions: [
          _DialogButton(
            text: 'Cancel',
            onPressed: () => Navigator.pop(dialogContext),
            isPrimary: false,
          ),
          _DialogButton(
            text: 'Update Task',
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                final updatedTask = task.copyWith(
                  title: titleController.text,
                  description: descController.text,
                  taskType: selectedType,
                  updatedAt: DateTime.now(),
                );
                context.read<TaskCubit>().updateTask(updatedTask);
                Navigator.pop(dialogContext);
              }
            },
            isPrimary: true,
            backgroundColor: Colors.blue,
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    final taskCubit = context.read<TaskCubit>();
    String? localSelectedType = _selectedType;
    bool? localSelectedStatus = _selectedStatus;
    String localSortBy = _sortBy;
    bool localAscending = _ascending;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return _EnhancedDialog(
            title: 'Filter & Sort Tasks',
            icon: Icons.filter_alt,
            iconColor: Colors.purple,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFilterSection(
                  title: 'Task Type',
                  icon: Icons.category,
                  children: [
                    _buildFilterChipGroup(
                      options: [
                        _FilterOption('All', null, localSelectedType == null),
                        _FilterOption('Personal', 'Personal',
                            localSelectedType == 'Personal'),
                        _FilterOption(
                            'Work', 'Work', localSelectedType == 'Work'),
                      ],
                      onSelected: (value) {
                        setDialogState(() => localSelectedType = value);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildFilterSection(
                  title: 'Status',
                  icon: Icons.task,
                  children: [
                    _buildFilterChipGroup(
                      options: [
                        _FilterOption('All', null, localSelectedStatus == null),
                        _FilterOption(
                            'Completed', true, localSelectedStatus == true),
                        _FilterOption(
                            'Pending', false, localSelectedStatus == false),
                      ],
                      onSelected: (value) {
                        setDialogState(() => localSelectedStatus = value);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildFilterSection(
                  title: 'Sort Options',
                  icon: Icons.sort,
                  children: [
                    _buildDropdownWithIcon(
                      value: localSortBy,
                      label: 'Sort By',
                      icon: Icons.sort_by_alpha,
                      items: const [
                        DropdownMenuItem(
                            value: 'createdAt', child: Text('Creation Date')),
                        DropdownMenuItem(value: 'title', child: Text('Title')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => localSortBy = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.swap_vert,
                              color: Colors.grey[600], size: 20),
                          const SizedBox(width: 12),
                          const Text('Sort Order:',
                              style: TextStyle(fontWeight: FontWeight.w500)),
                          const Spacer(),
                          Switch(
                            value: localAscending,
                            activeColor: Colors.purple,
                            onChanged: (value) {
                              setDialogState(() => localAscending = value);
                            },
                          ),
                          Text(
                            localAscending ? 'Ascending' : 'Descending',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              _DialogButton(
                text: 'Reset',
                onPressed: () {
                  setDialogState(() {
                    localSelectedType = null;
                    localSelectedStatus = null;
                    localSortBy = 'createdAt';
                    localAscending = false;
                  });
                },
                isPrimary: false,
                backgroundColor: Colors.orange,
              ),
              _DialogButton(
                text: 'Apply',
                onPressed: () {
                  setState(() {
                    _selectedType = localSelectedType;
                    _selectedStatus = localSelectedStatus;
                    _sortBy = localSortBy;
                    _ascending = localAscending;
                  });
                  taskCubit.filterByType(localSelectedType);
                  taskCubit.filterByStatus(localSelectedStatus);
                  taskCubit.sortTasks(localSortBy, localAscending);
                  Navigator.pop(context);
                },
                isPrimary: true,
                backgroundColor: Colors.purple,
              ),
            ],
          );
        },
      ),
    );
  }

  void _showImportDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => _EnhancedDialog(
        title: 'Import Tasks',
        icon: Icons.file_upload,
        iconColor: Colors.blue,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[300], size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Supported Format',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Select a JSON file containing tasks. The file should follow the expected task format with fields like title, description, taskType, etc.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber,
                      color: Colors.orange[700], size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Existing tasks will be preserved. Duplicates will be ignored.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          _DialogButton(
            text: 'Cancel',
            onPressed: () => Navigator.pop(dialogContext),
            isPrimary: false,
          ),
          _DialogButton(
            text: 'Select File',
            onPressed: () {
              Navigator.pop(dialogContext);
              _pickAndImportJsonFile();
            },
            isPrimary: true,
            backgroundColor: Colors.blue,
          ),
        ],
      ),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (dialogContext) => _EnhancedDialog(
        title: 'Delete Task',
        icon: Icons.warning_amber,
        iconColor: Colors.orange,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Are you sure you want to delete this task?',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange[700], size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This action cannot be undone.',
                      style: TextStyle(
                        color: Colors.orange[800],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          _DialogButton(
            text: 'Cancel',
            onPressed: () => Navigator.pop(dialogContext),
            isPrimary: false,
          ),
          _DialogButton(
            text: 'Delete',
            onPressed: () {
              context.read<TaskCubit>().deleteTask(id);
              Navigator.pop(dialogContext);
            },
            isPrimary: true,
            backgroundColor: Colors.red,
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAll() {
    final taskCount = _getCurrentTaskCount();

    if (taskCount == 0) {
      _showEnhancedSnackBar(
        message: 'No tasks to delete',
        isSuccess: false,
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => _EnhancedDialog(
        title: 'Delete All Tasks',
        icon: Icons.delete_forever,
        iconColor: Colors.red,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This will permanently delete all $taskCount task${taskCount != 1 ? 's' : ''}.',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.red[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This action cannot be undone. All your tasks will be permanently removed.',
                      style: TextStyle(
                        color: Colors.red[800],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_hasFiltersActive()) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(Icons.filter_alt, color: Colors.orange[700], size: 16),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Note: This will delete ALL tasks, not just filtered ones.',
                        style: TextStyle(
                          color: Colors.orange[800],
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          _DialogButton(
            text: 'Cancel',
            onPressed: () => Navigator.pop(dialogContext),
            isPrimary: false,
          ),
          _DialogButton(
            text: 'Delete All',
            onPressed: () {
              Navigator.pop(dialogContext);
              _deleteAllTasks();
            },
            isPrimary: true,
            backgroundColor: Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildTextFieldWithIcon({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isRequired = false,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: '$label${isRequired ? ' *' : ''}',
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.grey[600]),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildDropdownWithIcon({
    required String value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<String>> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            labelText: label,
            border: InputBorder.none,
            prefixIcon: Icon(icon, color: Colors.grey[600]),
          ),
          items: items,
          onChanged: onChanged,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildFilterSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.purple, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  Widget _buildFilterChipGroup({
    required List<_FilterOption> options,
    required Function(dynamic) onSelected,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        return FilterChip(
          label: Text(option.label),
          selected: option.isSelected,
          onSelected: (selected) => onSelected(option.value),
          selectedColor: _getChipColor(option.value),
          checkmarkColor: Colors.white,
          labelStyle: TextStyle(
            color: option.isSelected ? Colors.white : Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
          backgroundColor: Colors.grey[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: option.isSelected
                  ? _getChipColor(option.value)!
                  : Colors.grey[300]!,
              width: 1.5,
            ),
          ),
        );
      }).toList(),
    );
  }

  Color? _getChipColor(dynamic value) {
    if (value == null) return Colors.grey;
    if (value == true) return Colors.green;
    if (value == false) return Colors.orange;
    if (value == 'Personal') return Colors.blue;
    if (value == 'Work') return Colors.purple;
    return Colors.grey;
  }

  Widget _buildStatsCard(int totalTasks, int completedTasks, int pendingTasks) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue[700]!, Colors.blue[800]!],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total', totalTasks, Icons.list_alt),
          _buildStatItem('Completed', completedTasks, Icons.check_circle),
          _buildStatItem('Pending', pendingTasks, Icons.access_time),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildActiveFiltersChips() {
    final hasFilters = _selectedType != null || _selectedStatus != null;
    if (!hasFilters) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text(
            'Active filters:',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(
              spacing: 8,
              children: [
                if (_selectedType != null)
                  Chip(
                    label: Text('Type: $_selectedType'),
                    backgroundColor: Colors.blue[50],
                    deleteIconColor: Colors.blue[700],
                    onDeleted: () {
                      setState(() => _selectedType = null);
                      context.read<TaskCubit>().filterByType(null);
                    },
                  ),
                if (_selectedStatus != null)
                  Chip(
                    label:
                        Text(_selectedStatus! ? 'Completed' : 'Not Completed'),
                    backgroundColor: Colors.orange[50],
                    deleteIconColor: Colors.orange[700],
                    onDeleted: () {
                      setState(() => _selectedStatus = null);
                      context.read<TaskCubit>().filterByStatus(null);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 20),
            const Text(
              'No tasks found',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Add some tasks to get started!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAddTaskDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Your First Task'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[700],
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.red[400],
            ),
            const SizedBox(height: 20),
            const Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Please try again later',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.read<TaskCubit>().loadTasks(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[700],
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndImportJsonFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        final file = File(filePath);

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => _EnhancedDialog(
            title: 'Importing Tasks',
            icon: Icons.file_upload,
            iconColor: Colors.blue,
            content: Row(
              children: [
                CircularProgressIndicator(color: Colors.blue[700]),
                const SizedBox(width: 16),
                const Text('Processing your file...'),
              ],
            ),
            actions: const [],
          ),
        );

        final tasks = await _parseJsonFile(file);
        Navigator.pop(context);

        if (tasks.isNotEmpty) {
          context.read<TaskCubit>().importTasks(tasks);
        } else {
          _showErrorDialog('No valid tasks found in the selected file.');
        }
      }
    } catch (e) {
      Navigator.pop(context);
      _showErrorDialog('Failed to import tasks: $e');
    }
  }

  Future<List<TaskEntity>> _parseJsonFile(File file) async {
    try {
      final contents = await file.readAsString();
      final jsonData = json.decode(contents);

      List<TaskEntity> tasks = [];

      if (jsonData is List) {
        for (var item in jsonData) {
          try {
            final task = _parseTaskFromJson(item);
            if (task != null) {
              tasks.add(task);
            }
          } catch (e) {
            print('Error parsing task: $e');
          }
        }
      } else if (jsonData is Map<String, dynamic>) {
        if (jsonData['tasks'] is List) {
          for (var item in jsonData['tasks']) {
            try {
              final task = _parseTaskFromJson(item);
              if (task != null) {
                tasks.add(task);
              }
            } catch (e) {
              print('Error parsing task: $e');
            }
          }
        }
      }

      return tasks;
    } catch (e) {
      throw Exception('Failed to parse JSON file: $e');
    }
  }

  TaskEntity? _parseTaskFromJson(Map<String, dynamic> json) {
    try {
      DateTime parseDate(dynamic date) {
        if (date == null) return DateTime.now();
        if (date is String) {
          final parsed = DateTime.tryParse(date);
          if (parsed != null) {
            return parsed.toLocal();
          }
          return DateTime.now();
        }
        return DateTime.now();
      }

      return TaskEntity(
        title: json['title']?.toString() ?? 'Untitled Task',
        description: json['description']?.toString() ?? '',
        taskType: json['taskType']?.toString() ?? 'Personal',
        isCompleted: json['isCompleted'] ?? false,
        createdAt: parseDate(json['createdAt']),
        updatedAt: parseDate(json['updatedAt']),
      );
    } catch (e) {
      print('Error creating task from JSON: $e');
      return null;
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => _EnhancedDialog(
        title: 'Import Error',
        icon: Icons.error_outline,
        iconColor: Colors.red,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Failed to import tasks:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                message,
                style: TextStyle(color: Colors.red[800]),
              ),
            ),
          ],
        ),
        actions: [
          _DialogButton(
            text: 'OK',
            onPressed: () => Navigator.pop(context),
            isPrimary: true,
            backgroundColor: Colors.red,
          ),
        ],
      ),
    );
  }

  void _deleteAllTasks() {
    context.read<TaskCubit>().deleteAllTasks();
  }

  int _getCurrentTaskCount() {
    final state = context.read<TaskCubit>().state;
    if (state is TaskLoaded) {
      return state.tasks.length;
    }
    return 0;
  }

  bool _hasFiltersActive() {
    return _selectedType != null ||
        _selectedStatus != null ||
        _searchController.text.isNotEmpty;
  }
}

class _EnhancedDialog extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget content;
  final List<Widget> actions;

  const _EnhancedDialog({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.content,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon and title
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Content
            content,
            const SizedBox(height: 24),
            // Actions
            if (actions.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: actions,
              ),
          ],
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;
  final Color? backgroundColor;

  const _DialogButton({
    required this.text,
    required this.onPressed,
    required this.isPrimary,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = backgroundColor ?? Theme.of(context).primaryColor;

    return Container(
      margin: const EdgeInsets.only(left: 8),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? color : Colors.grey[300],
          foregroundColor: isPrimary ? Colors.white : Colors.grey[700],
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isPrimary ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
    );
  }
}

class _FilterOption {
  final String label;
  final dynamic value;
  final bool isSelected;

  _FilterOption(this.label, this.value, this.isSelected);
}
