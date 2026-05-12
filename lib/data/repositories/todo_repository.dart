import 'package:dio/dio.dart';
import '../../core/errors/failures.dart';
import '../models/todo_model.dart';
import '../services/todo_service.dart';

abstract class TodoRepository {
  Future<List<Todo>> fetchTodos();
  Future<Todo> createTodo(Todo todo);
  Future<Todo> updateTodo(Todo todo);
  Future<void> deleteTodo(int id);
}

class TodoRepositoryImpl implements TodoRepository {
  final TodoService _todoService;

  TodoRepositoryImpl(this._todoService);

  @override
  Future<List<Todo>> fetchTodos() async {
    try {
      return await _todoService.getTodos();
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkFailure();
      }
      throw ServerFailure(e.message ?? 'Server error occurred');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<Todo> createTodo(Todo todo) async {
    try {
      return await _todoService.addTodo(todo);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkFailure();
      }
      throw ServerFailure(e.message ?? 'Server error occurred');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<Todo> updateTodo(Todo todo) async {
    try {
      return await _todoService.updateTodo(todo);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkFailure();
      }
      throw ServerFailure(e.message ?? 'Server error occurred');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> deleteTodo(int id) async {
    try {
      await _todoService.deleteTodo(id);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkFailure();
      }
      throw ServerFailure(e.message ?? 'Server error occurred');
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
