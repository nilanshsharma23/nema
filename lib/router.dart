import 'package:go_router/go_router.dart';
import 'package:nema/pages/auth/create_account_page.dart';
import 'package:nema/pages/home_page.dart';
import 'package:nema/pages/auth/sign_in_page.dart';
import 'package:nema/pages/profile_setup_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final GoRouter router = GoRouter(
  initialLocation: '/sign-in',
  redirect: (context, state) async {
    final SupabaseClient supabase = Supabase.instance.client;
    final User? user = supabase.auth.currentUser;

    if (user != null) {
      final Map<String, dynamic> profileSetupData = await supabase
          .from('profiles')
          .select('profile_setup')
          .eq('user_id', user.id)
          .single();

      return profileSetupData['profile_setup'] ? null : '/profile-setup';
    }

    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (context, state) => HomePage()),
    GoRoute(path: '/sign-in', builder: (context, state) => SignInPage()),
    GoRoute(
      path: '/profile-setup',
      builder: (context, state) => ProfileSetupPage(),
    ),
    GoRoute(
      path: '/create-account',
      builder: (context, state) => CreateAccountPage(),
    ),
  ],
);
