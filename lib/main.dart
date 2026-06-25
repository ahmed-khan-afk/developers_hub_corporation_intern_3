import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskflow/firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/firestore_datasource.dart';
import 'data/repositories/task_repository_impl.dart';
import 'presentation/bloc/task_bloc.dart';
import 'presentation/bloc/task_event.dart';
import 'presentation/screens/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.bgDark,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  const userId = 'default_user';

  final firestoreDataSource = FirestoreDataSource(userId); // 👈 pass userId
  final taskRepository = TaskRepositoryImpl(firestoreDataSource);

  runApp(TaskFlowApp(
    taskRepository: taskRepository,
    firestoreDataSource: firestoreDataSource,
  ));
}

class TaskFlowApp extends StatelessWidget {
  final TaskRepositoryImpl taskRepository;
  final FirestoreDataSource firestoreDataSource;

  const TaskFlowApp({
    super.key,
    required this.taskRepository,
    required this.firestoreDataSource,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TaskBloc(
        taskRepository,
        firestoreDataSource,
      )..add(const LoadTasksEvent()),
      child: MaterialApp(
        title: 'TaskFlow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.dark,
        home: const SplashScreen(),
      ),
    );
  }
}