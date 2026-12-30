import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const double xxs = 4, xs = 8, sm = 12, md = 16, lg = 20, xl = 24;
  static const double xxl = 32, xxxl = 40, huge = 48, section = 64;
  static const screen = lg;
  static const card = md;
}

abstract final class AppSize {
  static const double touch = 48, button = 52;
  static const double iconSmall = 16,
      iconCompact = 20,
      icon = 24,
      iconLarge = 32;
  static const double maxContentWidth = 600;
}

abstract final class AppRadius {
  static const double small = 8,
      control = 10,
      card = 16,
      large = 20,
      sheet = 24;
  static const smallShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(small)),
  );
  static const cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(card)),
  );
  static const controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(control)),
  );
  static const sheetShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(sheet)),
  );
}

abstract final class AppElevation {
  static const double flat = 0, low = 1, modal = 2;
  static const shadow = Color(0x20111214);
}

abstract final class AppMotion {
  static const micro = Duration(milliseconds: 140);
  static const component = Duration(milliseconds: 200);
  static const screen = Duration(milliseconds: 280);
  static const standard = Curves.easeInOutCubic;
  static const enter = Curves.easeOutCubic;

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);

  static Duration duration(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  static final reducedTransitions = PageTransitionsTheme(
    builders: {
      for (final platform in TargetPlatform.values)
        platform: const _InstantTransition(),
    },
  );
  static final transitions = PageTransitionsTheme(
    builders: {
      ...const PageTransitionsTheme().builders,
      TargetPlatform.android: const _AndroidTransition(),
    },
  );
}

// Keep Android's predictive back gesture with the shorter screen duration.
class _AndroidTransition extends PredictiveBackPageTransitionsBuilder {
  const _AndroidTransition();
  @override
  Duration get transitionDuration => AppMotion.screen;
}

class _InstantTransition extends PageTransitionsBuilder {
  const _InstantTransition();
  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
