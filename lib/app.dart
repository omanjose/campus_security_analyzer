import 'package:campus_security_analyzer/repository/auth_repository.dart';
import 'package:campus_security_analyzer/repository/incident_repository.dart';
import 'package:campus_security_analyzer/screen/home_screen.dart';
import 'package:campus_security_analyzer/screen/login_screen.dart';
import 'package:campus_security_analyzer/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth_bloc/auth_bloc.dart';
import 'bloc/auth_bloc/auth_event.dart';
import 'bloc/auth_bloc/auth_state.dart';
import 'bloc/incident_bloc/incident_bloc.dart';
import 'bloc/incident_bloc/incident_event.dart';


class CampusSecurityApp extends StatelessWidget {
  const CampusSecurityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => AuthRepository()),
        RepositoryProvider(create: (context) => IncidentRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
            )..add(AuthCheckRequested()),
          ),
          BlocProvider(
            create: (context) => IncidentBloc(
              incidentRepository: context.read<IncidentRepository>(),
            )..add(LoadIncidents()),
          ),
        ],
        child: MaterialApp(
          title: 'Campus Security Analyzer',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.blue,
            primaryColor: AppColors.primary,
            scaffoldBackgroundColor: AppColors.background,
            // textTheme: GoogleFonts.poppinsTextTheme(),
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Brightness.light,
            ),
          ),
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthAuthenticated) {
                return const HomeScreen();
              }
              return const LoginScreen();
            },
          ),
        ),
      ),
    );
  }
}