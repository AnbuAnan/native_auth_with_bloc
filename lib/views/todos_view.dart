import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/todo/todos_bloc.dart';
import '../core/theme.dart';

class TodosView extends StatefulWidget {
  const TodosView({super.key});

  @override
  State<TodosView> createState() => _TodosViewState();
}

class _TodosViewState extends State<TodosView> {
  @override
  void initState() {
    super.initState();
    final s = context.read<TodosBloc>().state;
    if (s.status == TodoStatus.initial) {
      context.read<TodosBloc>().add(TodoFetched());
    }
  }

  Future<void> _showTodoDialog({int? id, String initialTitle = ''}) async {
    final controller = TextEditingController(text: initialTitle);
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(id == null ? 'New todo' : 'Edit todo'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'What needs doing?'),
          onSubmitted: (v) => Navigator.of(dialogContext).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(id == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
    if (title == null || title.isEmpty || !mounted) return;
    if (id == null) {
      context.read<TodosBloc>().add(TodoAdded(title));
    } else {
      context.read<TodosBloc>().add(TodoUpdated(id, title));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTodoDialog(),
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<TodosBloc, TodoState>(
        builder: (context, state) {
          switch (state.status) {
            case TodoStatus.initial:
            case TodoStatus.loading:
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            case TodoStatus.error:
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      color: AppColors.danger,
                      size: 42,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Couldn't load todos",
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.error,
                      style: const TextStyle(color: AppColors.textDim),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<TodosBloc>().add(TodoFetched()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            case TodoStatus.loaded:
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: state.todos.length + 1,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Todos',
                          style: TextStyle(
                            color: AppColors.text,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${state.done}/${state.total} done · stored locally with Hive',
                          style: const TextStyle(color: AppColors.textDim),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: state.inprogress,
                            minHeight: 8,
                            backgroundColor: AppColors.surfaceAlt,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    );
                  }
                  final t = state.todos[i - 1];
                  return Dismissible(
                    key: ValueKey(t.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) =>
                        context.read<TodosBloc>().add(TodoDeleted(t.id)),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: AppColors.danger,
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: CheckboxListTile(
                        value: t.completed,
                        activeColor: AppColors.primary,
                        onChanged: (_) =>
                            context.read<TodosBloc>().add(TodoToggle(t.id)),
                        title: Text(
                          t.title,
                          style: TextStyle(
                            color: t.completed
                                ? AppColors.textMuted
                                : AppColors.text,
                            decoration: t.completed
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        secondary: IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          onPressed: () => _showTodoDialog(
                            id: t.id,
                            initialTitle: t.title,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
          }
        },
      ),
    );
  }
}
