import 'package:flutter/material.dart';

import '../theme/app_color.dart';

class Snackbars {
  static showTextSnackBar({required text, required context, required type}) {
    if (type == "error") {
      return ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(text),
        backgroundColor: Colors.red,
      ));
    } else if (type == "success") {
      return ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(text),
        backgroundColor: Colors.green,
      ));
    } else {
      return ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(text),
        backgroundColor: AppColor.primaryColor,
      ));
    }
  }

// static _showToast(text, type) {
//   return Container(
//     padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
//     decoration: BoxDecoration(
//       borderRadius: BorderRadius.circular(5.0),
//       color: type == "success" ? Colors.green : Colors.red,
//     ),
//     width: 350,
//     child: Text(
//       text,
//       style: const TextStyle(color: AppColor.backgroundColor, fontSize: 14),
//     ),
//   );
// }
}

class CircleProgressIndicatorSmall extends StatelessWidget {
  const CircleProgressIndicatorSmall({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 25,
      width: 25,
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColor.primaryColor),
        strokeWidth: 3,
      ),
    );
  }
}

class CircleProgressButton extends StatelessWidget {
  const CircleProgressButton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 18,
      width: 18,
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        strokeWidth: 2,
      ),
    );
  }
}

class CircleProgressIndicatorMedium extends StatelessWidget {
  const CircleProgressIndicatorMedium({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 30,
      width: 30,
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColor.primaryColor),
      ),
    );
  }
}

class CircleProgressIndicatorLarge extends StatelessWidget {
  const CircleProgressIndicatorLarge({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 35,
      width: 35,
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColor.primaryColor),
      ),
    );
  }
}

class CustomProgress {
  Widget circularProgress() {
    return Container(
      margin: const EdgeInsets.only(right: 15),
      child: const SizedBox(
        width: 25,
        height: 25,
        child: CircularProgressIndicator(
          strokeWidth: 2.0,
          valueColor: AlwaysStoppedAnimation<Color>(AppColor.primaryColor),
        ),
      ),
    );
  }

  Widget circularProgressFloat() {
    return const CircularProgressIndicator(
      strokeWidth: 2.0,
      valueColor: AlwaysStoppedAnimation<Color>(AppColor.primaryColor),
    );
  }
}
