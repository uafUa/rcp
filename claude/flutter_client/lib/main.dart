import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'theme/app_theme.dart';
import 'models/nav_item.dart';
import 'models/recipe.dart';
import 'services/grpc_service.dart';
import 'services/recipe_service.dart';
import 'providers/recipe_provider.dart';
import 'providers/ingredient_provider.dart';
import 'providers/shopping_list_provider.dart';
import 'providers/taxonomy_provider.dart';
import 'pages/recipe_list_page.dart';
import 'pages/recipe_detail_page.dart';
import 'pages/scaling_workspace_page.dart';
import 'pages/shopping_list_page.dart';
import 'pages/ingredient_library_page.dart';
import 'pages/form_library_page.dart';
import 'pages/measurement_units_page.dart';
import 'pages/taxonomy_page.dart';
import 'widgets/desktop_sidebar.dart';
import 'widgets/mobile_bottom_nav.dart';
import 'utils/responsive.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create service instances and connect to gRPC server
    final grpcService = GrpcService();
    grpcService.connect();

    final recipeService = RecipeService(grpcService);
    recipeService.setUseMockData(false);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RecipeProvider(recipeService)),
        ChangeNotifierProvider(create: (_) {
          final provider = IngredientProvider(recipeService);
          provider.loadMeasurementUnits();
          return provider;
        }),
        ChangeNotifierProvider(create: (_) => ShoppingListProvider(recipeService)),
        ChangeNotifierProvider(create: (_) {
          final provider = TaxonomyProvider(recipeService);
          provider.loadAll();
          return provider;
        }),
      ],
      child: MaterialApp.router(
        title: 'Pastry Recipe Manager',
        theme: AppTheme.lightTheme,
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// Router configuration
final _router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return MainScaffold(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          name: 'recipes',
          builder: (context, state) => const RecipeListPage(),
        ),
        GoRoute(
          path: '/shopping',
          name: 'shopping',
          builder: (context, state) => const ShoppingListPage(),
        ),
        GoRoute(
          path: '/ingredients',
          name: 'ingredients',
          builder: (context, state) => const IngredientLibraryPage(),
        ),
        GoRoute(
          path: '/forms',
          name: 'forms',
          builder: (context, state) => const FormLibraryPage(),
        ),
        GoRoute(
          path: '/units',
          name: 'units',
          builder: (context, state) => const MeasurementUnitsPage(),
        ),
        GoRoute(
          path: '/taxonomy',
          name: 'taxonomy',
          builder: (context, state) => const TaxonomyPage(),
        ),
      ],
    ),
    GoRoute(
      path: '/recipe-detail',
      name: 'recipe-detail',
      builder: (context, state) {
        final recipe = state.extra as Recipe;
        return RecipeDetailPage(recipe: recipe);
      },
    ),
    GoRoute(
      path: '/scaling',
      name: 'scaling',
      builder: (context, state) {
        final recipe = state.extra as Recipe?;
        return ScalingWorkspacePage(initialRecipe: recipe);
      },
    ),
  ],
);

// Main scaffold with navigation
class MainScaffold extends StatefulWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  final List<NavItem> _navItems = [
    const NavItem(
      id: 'recipes',
      icon: Icons.restaurant_menu,
      label: 'Recipes',
      route: '/',
    ),
    const NavItem(
      id: 'shopping',
      icon: Icons.shopping_cart,
      label: 'Shopping',
      route: '/shopping',
    ),
    const NavItem(
      id: 'ingredients',
      icon: Icons.kitchen,
      label: 'Ingredients',
      route: '/ingredients',
    ),
    const NavItem(
      id: 'forms',
      icon: Icons.bento,
      label: 'Forms',
      route: '/forms',
    ),
    const NavItem(
      id: 'units',
      icon: Icons.straighten,
      label: 'Units',
      route: '/units',
    ),
  ];

  void _onNavigate(String route) {
    context.go(route);
  }

  int _getCurrentIndex(String location) {
    return _navItems.indexWhere((item) => item.route == location);
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _getCurrentIndex(location);

    if (isDesktop) {
      // Desktop layout with sidebar
      return Scaffold(
        body: Row(
          children: [
            DesktopSidebar(
              currentRoute: location,
              onNavigate: _onNavigate,
            ),
            Expanded(child: widget.child),
          ],
        ),
      );
    }

    // Mobile/Tablet layout with bottom navigation
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: isMobile
          ? MobileBottomNav(
              currentIndex: currentIndex >= 0 ? currentIndex : 0,
              onTap: (index) => _onNavigate(_navItems[index].route),
              items: _navItems,
            )
          : null,
    );
  }
}
