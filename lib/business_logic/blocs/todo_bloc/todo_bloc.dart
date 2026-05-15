import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/todo_model.dart';
import '../../../data/repositories/todo_repository.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final TodoRepository todoRepository;
  
  // Keep local copy to update UI since DummyJSON doesn't persist changes
  List<Todo> _localTodos = [];

  TodoBloc({required this.todoRepository}) : super(TodoInitial()) {
    on<FetchTodos>(_onFetchTodos);
    on<AddTodo>(_onAddTodo);
    on<UpdateTodo>(_onUpdateTodo);
    on<DeleteTodo>(_onDeleteTodo);
    on<ToggleTodoCompletion>(_onToggleTodoCompletion);
  }

  Future<void> _onFetchTodos(FetchTodos event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    try {
      final todos = await todoRepository.fetchTodos();
      _localTodos = List.from(todos);
      emit(TodoLoaded(_localTodos));
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  Future<void> _onAddTodo(AddTodo event, Emitter<TodoState> emit) async {
    try {
      final newTodo = await todoRepository.createTodo(event.todo);
      // Faking the ID for new items since API might just return standard response
      final todoWithFakeId = newTodo.copyWith(id: DateTime.now().millisecondsSinceEpoch);
      _localTodos.insert(0, todoWithFakeId);
      emit(const TodoActionSuccess('Todo added successfully'));
      emit(TodoLoaded(List.from(_localTodos)));
    } catch (e) {
      emit(TodoError(e.toString()));
      emit(TodoLoaded(List.from(_localTodos))); // Revert back to list
    }
  }

  Future<void> _onUpdateTodo(UpdateTodo event, Emitter<TodoState> emit) async {
    try {
      // Find and update local list optimistically or wait for response
      final updatedTodo = await todoRepository.updateTodo(event.todo);
      
      final index = _localTodos.indexWhere((t) => t.id == event.todo.id);
      if (index != -1) {
        _localTodos[index] = updatedTodo;
      }
      
      emit(const TodoActionSuccess('Todo updated successfully'));
      emit(TodoLoaded(List.from(_localTodos)));
    } catch (e) {
      emit(TodoError(e.toString()));
      emit(TodoLoaded(List.from(_localTodos)));
    }
  }

  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    try {
      await todoRepository.deleteTodo(event.id);
      
      _localTodos.removeWhere((t) => t.id == event.id);
      
      emit(const TodoActionSuccess('Todo deleted successfully'));
      emit(TodoLoaded(List.from(_localTodos)));
    } catch (e) {
      emit(TodoError(e.toString()));
      emit(TodoLoaded(List.from(_localTodos)));
    }
  }

  Future<void> _onToggleTodoCompletion(ToggleTodoCompletion event, Emitter<TodoState> emit) async {
    try {
      final index = _localTodos.indexWhere((t) => t.id == event.id);
      if (index != -1) {
        final currentTodo = _localTodos[index];
        final updatedTodo = currentTodo.copyWith(completed: event.completed);
        
        // Optimistic update
        _localTodos[index] = updatedTodo;
        emit(TodoLoaded(List.from(_localTodos)));
        
        // Background sync
        await todoRepository.updateTodo(updatedTodo);
      }
    } catch (e) {
      // Revert if error
      final index = _localTodos.indexWhere((t) => t.id == event.id);
      if (index != -1) {
        final currentTodo = _localTodos[index];
        _localTodos[index] = currentTodo.copyWith(completed: !event.completed);
      }
      emit(TodoError(e.toString()));
      emit(TodoLoaded(List.from(_localTodos)));
    }
  }
}
