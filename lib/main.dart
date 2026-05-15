import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/network/dio_client.dart';
import 'data/repositories/todo_repository.dart';
import 'data/services/todo_service.dart';
import 'business_logic/blocs/todo_bloc/todo_bloc.dart';
import 'presentation/routes/app_routes.dart';
import 'shared/themes/app_theme.dart';

void main() {
  final dioClient = DioClient();
  final todoService = TodoService(dioClient);
  final todoRepository = TodoRepositoryImpl(todoService);

  runApp(MyApp(todoRepository: todoRepository));
}

class MyApp extends StatelessWidget {
  final TodoRepository todoRepository;

  const MyApp({super.key, required this.todoRepository});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TodoBloc>(
          create: (context) => TodoBloc(todoRepository: todoRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Todo Management App',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}
