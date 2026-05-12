import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/todo_model.dart';

class TodoService {
  final DioClient _dioClient;

  TodoService(this._dioClient);

  Future<List<Todo>> getTodos() async {
    try {
      final response = await _dioClient.dio.get(ApiConstants.todosEndpoint);
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = response.data['todos'];
        return jsonList.map((json) => Todo.fromJson(json)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Todo> addTodo(Todo todo) async {
    try {
      final response = await _dioClient.dio.post(
        '${ApiConstants.todosEndpoint}/add',
        data: {
          'todo': todo.todo,
          'completed': todo.completed,
          'userId': todo.userId,
        },
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return Todo.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Todo> updateTodo(Todo todo) async {
    try {
      final response = await _dioClient.dio.put(
        '${ApiConstants.todosEndpoint}/${todo.id}',
        data: {
          'todo': todo.todo,
          'completed': todo.completed,
        },
      );
      if (response.statusCode == 200) {
        return Todo.fromJson(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTodo(int id) async {
    try {
      final response = await _dioClient.dio.delete(
        '${ApiConstants.todosEndpoint}/$id',
      );
      if (response.statusCode != 200) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } catch (e) {
      rethrow;
    }
  }
}
