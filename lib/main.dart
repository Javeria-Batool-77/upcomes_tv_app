// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Theme imports
import 'package:upcomes_tv_app/theme/theme_manager.dart';
import 'package:upcomes_tv_app/theme/light_theme.dart';
import 'package:upcomes_tv_app/theme/dark_theme.dart';

// Screen imports
import 'package:upcomes_tv_app/Screens/Login_Signup/loginScreen.dart';

// Bloc imports
import 'package:upcomes_tv_app/blocs/nav_bloc/nav_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_bloc.dart' as fav;
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_event.dart' as fav_event;
import 'package:upcomes_tv_app/blocs/settings_bloc/settings_bloc.dart';
import 'package:upcomes_tv_app/blocs/search_bloc/search_bloc.dart' as search;
import 'package:upcomes_tv_app/blocs/search_bloc/search_event.dart' as search_event;
import 'package:upcomes_tv_app/blocs/home_bloc/home_bloc.dart' as home;
import 'package:upcomes_tv_app/blocs/home_bloc/home_event.dart' as home_event;
import 'package:upcomes_tv_app/blocs/profile_bloc/profile_bloc.dart';
import 'package:upcomes_tv_app/blocs/subscription_bloc/subscription_bloc.dart' as sub;
import 'package:upcomes_tv_app/blocs/subscription_bloc/subscription_bloc.dart' as sub_event;
import 'package:upcomes_tv_app/blocs/login_bloc/login_bloc.dart';
import 'package:upcomes_tv_app/blocs/login_bloc/login_state.dart';
import 'package:upcomes_tv_app/blocs/continue_watching_bloc/continue_watching_bloc.dart';
import 'package:upcomes_tv_app/blocs/continue_watching_bloc/continue_watching_event.dart' as cw_event;

// Additional bloc imports (with correct aliases)
import 'package:upcomes_tv_app/blocs/movie_detail_bloc/movie_detail_bloc.dart' as movie_detail;
import 'package:upcomes_tv_app/blocs/movie_detail_bloc/movie_detail_event.dart' as movie_detail_event;
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_bloc.dart' as series_detail;
import 'package:upcomes_tv_app/blocs/series_detail_bloc/series_detail_event.dart' as series_detail_event;
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_bloc.dart' as live_channel;
import 'package:upcomes_tv_app/blocs/live_channel_bloc/live_channel_event.dart' as live_channel_event;

// Service imports
import 'package:upcomes_tv_app/services/content_service.dart';
import 'package:upcomes_tv_app/services/favourites_service.dart';
import 'package:upcomes_tv_app/services/continue_watching_service.dart';
import 'package:upcomes_tv_app/services/auth_service/profile_service.dart';
import 'package:upcomes_tv_app/services/auth_service/auth_service.dart';
import 'package:upcomes_tv_app/services/auth_service/forget_password_service.dart';
import 'package:upcomes_tv_app/services/payment_service.dart';

late Size mq;
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final contentService = ContentService();
  final favoriteService = FavoriteService();
  final continueWatchingService = ContinueWatchingService();
  final profileService = ProfileService();
  final authService = AuthService();
  final forgetPasswordService = ForgetPasswordService();
  final paymentService = PaymentService();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<NavBloc>(create: (_) => NavBloc()),
        BlocProvider<LoginBloc>(
          create: (_) => LoginBloc(authService: authService),
        ),
        BlocProvider<fav.FavouritesBloc>(
          // Correct: Instantiate the BLoC class (fav.FavouritesBloc) 
          // and pass the service instance (favoriteService) to its constructor.
          create: (_) => fav.FavouritesBloc(favouritesService: favoriteService),
        ),
        BlocProvider<SettingsBloc>(
          create: (_) => SettingsBloc(
            profileService: profileService,
            authService: authService,
          ),
        ),
        BlocProvider<search.SearchBloc>(
          create: (context) => search.SearchBloc(
          ),
        ),
        BlocProvider<home.HomeBloc>(
          create: (context) => home.HomeBloc(
            contentService: contentService,
            continueWatchingService: continueWatchingService,
          ),
        ),
        BlocProvider<ContinueWatchingBloc>(
          create: (_) => ContinueWatchingBloc(),
        ),
        BlocProvider<ProfileBloc>(
          create: (_) => ProfileBloc(
            profileService: profileService,
            forgetPasswordService: forgetPasswordService,
          ),
        ),
        BlocProvider<sub.SubscriptionBloc>(
          create: (_) => sub.SubscriptionBloc(paymentService: paymentService),
        ),
        BlocProvider<movie_detail.MovieDetailBloc>(
          create: (context) => movie_detail.MovieDetailBloc(
            contentService: contentService,
            favouritesBloc: context.read<fav.FavouritesBloc>(),
          ),
        ),

        BlocProvider<series_detail.SeriesDetailBloc>(
          create: (context) => series_detail.SeriesDetailBloc(
            contentService: contentService,
            favouritesBloc: context.read<fav.FavouritesBloc>(),
            ),
        ),
        BlocProvider<live_channel.LiveChannelBloc>(
          create: (context) => live_channel.LiveChannelBloc(
            contentService: contentService,
            favouritesBloc: context.read<fav.FavouritesBloc>(),
          ),
        ),
      ],
      child: ChangeNotifierProvider(
        create: (_) => ThemeManager(),
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);

    return BlocListener<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state.status == LoginStatus.success && state.userId != null) {
          final userId = state.userId!;
          print('✅ User logged in. Setting user ID in all dependent blocs: $userId');

          // Core blocs
          context.read<sub.SubscriptionBloc>().add(sub_event.SetUserId(userId));
          print("➡ SubscriptionBloc userId set: $userId");

          context.read<fav.FavouritesBloc>().add(fav_event.SetUserId(userId));
          print("➡ FavouritesBloc userId set: $userId");

          context.read<home.HomeBloc>().add(home_event.SetUserId(userId));
          print("➡ HomeBloc userId set: $userId");

          context.read<ContinueWatchingBloc>().add(cw_event.SetUserId(userId));
          print("➡ ContinueWatchingBloc userId set: $userId");

          // Additional blocs
          context.read<movie_detail.MovieDetailBloc>().add(movie_detail_event.SetUserId(userId));
          print("➡ MovieDetailBloc userId set: $userId");

          context.read<series_detail.SeriesDetailBloc>().add(series_detail_event.SetUserId(userId));
          print("➡ SeriesDetailBloc userId set: $userId");

          context.read<live_channel.LiveChannelBloc>().add(live_channel_event.SetUserId(userId));
          print("➡ LiveChannelBloc userId set: $userId");

          context.read<search.SearchBloc>().add(search_event.SetUserId(userId));
          print("➡ SearchBloc userId set: $userId");
        }
      },
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Upcomes TV App',
        theme: lightThemeData,
        darkTheme: darkThemeData,
        themeMode: themeManager.themeMode,
        home: const LoginScreen(),
      ),
    );
  }
}
