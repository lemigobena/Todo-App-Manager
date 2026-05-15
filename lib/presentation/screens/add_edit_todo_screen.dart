import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../business_logic/blocs/todo_bloc/todo_bloc.dart';
import '../../business_logic/blocs/todo_bloc/todo_event.dart';
import '../../data/models/todo_model.dart';

class AddEditTodoScreen extends StatefulWidget {
  final Todo? todoToEdit;

  const AddEditTodoScreen({super.key, this.todoToEdit});

  @override
  State<AddEditTodoScreen> createState() => _AddEditTodoScreenState();
}

class _AddEditTodoScreenState extends State<AddEditTodoScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  bool _isCompleted = false;

  bool get isEditing => widget.todoToEdit != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todoToEdit?.todo ?? '');
    _isCompleted = widget.todoToEdit?.completed ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (isEditing) {
        final updatedTodo = widget.todoToEdit!.copyWith(
          todo: _titleController.text.trim(),
          completed: _isCompleted,
        );
        context.read<TodoBloc>().add(UpdateTodo(updatedTodo));
      } else {
        final newTodo = Todo(
          id: 0, // Will be ignored by API or handled by bloc
          todo: _titleController.text.trim(),
          completed: _isCompleted,
          userId: 1, // Default user ID for DummyJSON
        );
        context.read<TodoBloc>().add(AddTodo(newTodo));
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Todo' : 'Add Todo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  hintText: 'Enter task description',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Task cannot be empty';
                  }
                  if (value.trim().length < 3) {
                    return 'Must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Completed'),
                value: _isCompleted,
                onChanged: (val) {
                  setState(() {
                    _isCompleted = val;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submit,
                child: Text(isEditing ? 'Save Changes' : 'Add Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
