import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../business_logic/blocs/todo_bloc/todo_bloc.dart';
import '../../business_logic/blocs/todo_bloc/todo_event.dart';
import '../../business_logic/blocs/todo_bloc/todo_state.dart';
import '../routes/app_routes.dart';
import '../widgets/todo_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TodoBloc>().add(FetchTodos());
  }

  void _showDeleteConfirmation(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Todo'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<TodoBloc>().add(DeleteTodo(id));
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todos'),
      ),
      body: BlocConsumer<TodoBloc, TodoState>(
        listener: (context, state) {
          if (state is TodoActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          } else if (state is TodoError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        buildWhen: (previous, current) => current is! TodoActionSuccess && current is! TodoActionInProgress,
        builder: (context, state) {
          if (state is TodoLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TodoError && context.read<TodoBloc>().state is! TodoLoaded) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<TodoBloc>().add(FetchTodos()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          } else if (state is TodoLoaded) {
            if (state.todos.isEmpty) {
              return const Center(child: Text('No tasks available. Add one!'));
            }
            return RefreshIndicator(
              onRefresh: () async {
                context.read<TodoBloc>().add(FetchTodos());
              },
              child: ListView.builder(
                itemCount: state.todos.length,
                itemBuilder: (context, index) {
                  final todo = state.todos[index];
                  return TodoCard(
                    todo: todo,
                    onToggle: () {
                      context.read<TodoBloc>().add(
                        ToggleTodoCompletion(todo.id, !todo.completed),
                      );
                    },
                    onDelete: () => _showDeleteConfirmation(context, todo.id),
                    onEdit: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.addEditTodo,
                        arguments: {'todo': todo},
                      );
                    },
                  );
                },
              ),
            );
          }
          return const Center(child: Text('Unexpected State'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.addEditTodo);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
