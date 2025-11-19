import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_color.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData lightTheme(BuildContext context) {
    final ThemeData base = ThemeData.light();
    return base.copyWith(
      unselectedWidgetColor: AppColor.colorGray12,
      primaryColor: AppColor.primaryColor,
      scaffoldBackgroundColor: AppColor.backgroundColor,
      brightness: Brightness.light,
      cardTheme: const CardThemeData(
        color: AppColor.backgroundColor,
      ),
      textTheme: GoogleFonts.montserratTextTheme(
          Theme.of(context).textTheme
      ),
      dividerColor: Colors.transparent,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      secondaryHeaderColor: Colors.white,
      colorScheme: const ColorScheme.light(),
      // backgroundColor: Colors.white,
      tabBarTheme: const TabBarThemeData(
        labelColor: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        iconTheme: IconThemeData(
          color: Colors.white,
        ),
        backgroundColor: AppColor.backgroundColor,
      ),
      canvasColor: AppColor.backgroundColor,
    );
  }
}

extension ThemeTextExtension on TextTheme {
  TextStyle? get darkHintStyle =>
      bodyMedium?.copyWith(color: AppColor.secondaryTextColor);

  TextStyle? get lightHintStyle =>
      titleSmall?.copyWith(color: AppColor.secondaryTextColor);

  TextStyle? get tabSelectedTextStyle => bodySmall?.copyWith(fontSize: 12);

  TextStyle? get tabUnSelectedTextStyle => bodySmall?.copyWith(fontSize: 10);

  TextStyle? get cardTextStyle => bodySmall?.copyWith(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: Colors.black,
  );

  TextStyle? get tagTextStyle => bodySmall?.copyWith(
    fontSize: 10,
  );

  TextStyle? get ratingTextStyle => bodySmall?.copyWith(
    fontSize: 10,
  );
}
// appbar style
const kAppBarTextStyle = TextStyle(
    fontSize: 18,
    color: AppColor.primaryColor,
    fontWeight: FontWeight.w600
);

// button style
const kTextStyleButton = TextStyle(
    fontSize: 16,
    color: AppColor.primaryColor,
    fontWeight: FontWeight.w600
);


// text style primary
const kTextStyleH = TextStyle(
  fontSize: 32,
  color: AppColor.primaryColor,
);
const kTextStyleH1 = TextStyle(
  fontSize: 26,
  color: AppColor.primaryColor,
);
const kTextStyleH2 = TextStyle(
  fontSize: 24,
  color: AppColor.primaryColor,
);
const kTextStyleH3 = TextStyle(
  fontSize: 22,
  color: AppColor.primaryColor,
);
const kTextStyleH4 = TextStyle(
  fontSize: 20,
  color: AppColor.primaryColor,
);

const kTextStyle = TextStyle(
  fontSize: 18,
  color: AppColor.primaryColor,
);
const kTextStyle1 = TextStyle(
  fontSize: 16,
  color: AppColor.primaryColor,
);
const kTextStyle2 = TextStyle(
    fontSize: 14,
    color: AppColor.primaryColor,
    fontWeight: FontWeight.w500

);
const kTextStyle3 = TextStyle(
  fontSize: 12,
  color: AppColor.primaryColor,
);
const kTextStyle4 = TextStyle(
  fontSize: 10,
  color: AppColor.colorGray18,
);
const kTextStyleTab = TextStyle(
    fontSize: 15,
    color: AppColor.primaryColor,
    fontWeight: FontWeight.w600
);