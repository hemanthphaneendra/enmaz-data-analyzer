import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../theme/app_color.dart';

void onLoading(BuildContext context, String msg) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        child: ResponsiveBuilder(
          breakpoints: const ScreenBreakpoints(desktop: 900, tablet: 500, watch: 200),
          builder: (context, sizingInformation) {
            return Container(
              width:
                  sizingInformation.deviceScreenType == DeviceScreenType.tablet
                      ? 300
                      : null,
              padding: const EdgeInsets.only(
                top: 20,
                bottom: 20,
                left: 20,
                right: 20,
              ),
              child: Row(
                children: [
                  const CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColor.primaryColor),
                  ),
                  const SizedBox(
                    width: 20,
                  ),
                  Expanded(
                    child: Text(
                      msg,
                      style: const TextStyle(
                        color: AppColor.colorGray17,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}
