import 'package:flutter/material.dart';

/// One place for every icon, so the outline style stays consistent.
/// Material outlined icons are bundled with Flutter (no network, no package).
/// Directional icons (chevrons, back) mirror automatically in RTL.
abstract final class AppIcons {
  static const IconData home = Icons.home_outlined;
  static const IconData homeSelected = Icons.home_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData bookmark = Icons.bookmark_border_rounded;
  static const IconData bookmarkSelected = Icons.bookmark_rounded;
  static const IconData settings = Icons.settings_outlined;
  static const IconData settingsSelected = Icons.settings_rounded;

  static const IconData back = Icons.arrow_back_ios_new_rounded;
  static const IconData chevron = Icons.chevron_right_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData check = Icons.check_rounded;
  static const IconData checkCircle = Icons.check_circle_rounded;
  static const IconData correct = Icons.check_rounded;
  static const IconData wrong = Icons.close_rounded;
  static const IconData info = Icons.info_outline_rounded;
  static const IconData error = Icons.error_outline_rounded;
  static const IconData warning = Icons.warning_amber_rounded;
  static const IconData empty = Icons.inbox_outlined;

  static const IconData learn = Icons.menu_book_outlined; // Barasho
  static const IconData duas = Icons.volunteer_activism_outlined; // Ducooyin
  static const IconData checklist =
      Icons.fact_check_outlined; // Liis-diyaargarow
  static const IconData guided = Icons.flag_outlined; // Guided mode
  static const IconData hajj = Icons.terrain_outlined; // Arafat
  static const IconData tools = Icons.grid_view_rounded;
  static const IconData tawafCounter = Icons.exposure_plus_1_rounded;
  static const IconData saiCounter = Icons.directions_walk_rounded;
  static const IconData progress = Icons.insights_rounded;
  static const IconData offline = Icons.cloud_off_rounded;
  static const IconData location = Icons.location_on_outlined; // Miqat pins
  static const IconData language = Icons.language_rounded;
  static const IconData theme = Icons.dark_mode_outlined;
  static const IconData textSize = Icons.text_fields_rounded;
  static const IconData audio = Icons.volume_up_outlined;
  static const IconData accessibility = Icons.accessibility_new_rounded;
  static const IconData about = Icons.info_outline_rounded;
  static const IconData evidence = Icons.bookmark_rounded;
  static const IconData favorite = Icons.favorite_border_rounded;
  static const IconData illustration = Icons.image_outlined;
  static const IconData pendingReview = Icons.hourglass_empty_rounded;
  static const IconData pendingFeature = Icons.construction_rounded;
  static const IconData privacy = Icons.shield_outlined;
  static const IconData account = Icons.person_off_outlined;
  static const IconData phone = Icons.phone_android_rounded;
  static const IconData audience = Icons.people_outline_rounded;
  static const IconData special = Icons.medical_services_outlined;

  static const IconData play = Icons.play_arrow_rounded;
  static const IconData pause = Icons.pause_rounded;
  static const IconData previous = Icons.skip_previous_rounded;
  static const IconData next = Icons.skip_next_rounded;
  static const IconData plus = Icons.add_rounded;
  static const IconData minus = Icons.remove_rounded;
  static const IconData reset = Icons.refresh_rounded;
}
